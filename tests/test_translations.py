import gettext
import importlib.util
import io
import json
import re
import tempfile
import unittest
import zipfile
from pathlib import Path


ROOT = Path(__file__).resolve().parent.parent
spec = importlib.util.spec_from_file_location("translations", ROOT / "tools" / "translations.py")
translations = importlib.util.module_from_spec(spec)
spec.loader.exec_module(translations)


class TranslationTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.template = translations.read_po(translations.TEMPLATE)
        cls.po = (ROOT / "translations" / "de.po").read_text(encoding="utf-8")

    def validate_modified(self, old, new, message):
        self.assertIn(old, self.po)
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory) / "de.po"
            path.write_text(self.po.replace(old, new, 1), encoding="utf-8")
            with self.assertRaisesRegex(ValueError, message):
                translations.validate_catalog(path, self.template)

    def test_project_paths_are_discovered_from_package_metadata(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            package = root / "widget-source"
            (package / "contents").mkdir(parents=True)
            (package / "metadata.json").write_text("{}", encoding="utf-8")
            tools = root / "tools"
            tools.mkdir()

            self.assertEqual(
                translations.locate_project(tools),
                (root, package, package / "metadata.json"),
            )

    def test_incomplete_clock_is_rejected(self):
        self.validate_modified(
            'msgstr "halb {next}"', 'msgstr ""', "incomplete clock translation"
        )

    def test_fuzzy_clock_message_is_rejected(self):
        self.validate_modified(
            'msgctxt "clock template half"',
            '#, fuzzy\nmsgctxt "clock template half"',
            "incomplete clock translation",
        )

    def test_invalid_clock_token_is_rejected(self):
        self.validate_modified(
            'msgstr "halb {next}"', 'msgstr "halb {tomorrow}"', "invalid token"
        )

    def test_missing_clock_token_is_rejected(self):
        self.validate_modified(
            'msgstr "halb {next}"', 'msgstr "halb"', "missing hour token"
        )

    def test_exact_hour_cannot_use_next_hour(self):
        self.validate_modified(
            'msgstr "{current} Uhr"', 'msgstr "{next} Uhr"', "exact hour"
        )

    def test_minute_number_is_required(self):
        self.validate_modified(
            'msgstr "{number} nach {current}"', 'msgstr "nach {current}"', "invalid number token"
        )

    def test_quarter_cannot_use_minute_number(self):
        self.validate_modified(
            'msgstr "Viertel nach {current}"',
            'msgstr "{number} nach {current}"',
            "invalid number token",
        )

    def test_ui_placeholder_is_required(self):
        self.validate_modified('msgstr "%1 %"', 'msgstr "Prozent"', "incorrect placeholders")

    def test_hour_unit_requires_one_number_token(self):
        self.validate_modified(
            'msgctxt "clock hour singular"\nmsgid "{number}"\nmsgstr "{number}"',
            'msgctxt "clock hour singular"\nmsgid "{number}"\nmsgstr "{number} {number}"',
            "invalid unit token",
        )

    def test_hour_unit_rejects_hour_tokens(self):
        self.validate_modified(
            'msgctxt "clock hour plural"\nmsgid "{number}"\nmsgstr "{number}"',
            'msgctxt "clock hour plural"\nmsgid "{number}"\nmsgstr "{current}"',
            "invalid unit token",
        )

    def test_minute_unit_requires_one_number_token(self):
        self.validate_modified(
            'msgctxt "clock minute plural"\nmsgid "{number}"\nmsgstr "{number}"',
            'msgctxt "clock minute plural"\nmsgid "{number}"\nmsgstr "{number} {number}"',
            "invalid unit token",
        )

    def test_translation_calls_outside_provider_are_rejected(self):
        with tempfile.TemporaryDirectory() as directory:
            source = Path(directory) / "component.qml"
            for call in ('i18nc("context", "Text")', 'i18ncp("context", "One", "Many", n)'):
                with self.subTest(call=call):
                    source.write_text(call, encoding="utf-8")
                    with self.assertRaisesRegex(ValueError, "put contextual Ki18n calls in Strings.qml"):
                        translations.check_source(source)

    def test_unsupported_translation_calls_are_rejected(self):
        with tempfile.TemporaryDirectory() as directory:
            source = Path(directory) / "component.qml"
            for call in ('i18ndc("domain", "context", "Text")', 'qsTrId("message")'):
                with self.subTest(call=call):
                    source.write_text(call, encoding="utf-8")
                    with self.assertRaisesRegex(ValueError, "use contextual Ki18n calls"):
                        translations.check_source(source)

    def test_qml_test_translations_match_the_catalog(self):
        for test_file, locale in (
            ("tst_localization.qml", "de"),
            ("tst_french.qml", "fr"),
            ("tst_spanish.qml", "es"),
            ("tst_portuguese.qml", "pt_BR"),
        ):
            with self.subTest(locale=locale):
                qml = (ROOT / "tests" / test_file).read_text(encoding="utf-8")
                mocked = dict(re.findall(r'"((?:clock |@)[^"]+)": "([^"]+)"', qml))
                catalog = {
                    context: value for (context, _), (value, fuzzy)
                    in translations.read_po(ROOT / "translations" / f"{locale}.po").items()
                    if not fuzzy
                }
                self.assertTrue(mocked)
                for context, value in mocked.items():
                    self.assertEqual(value, catalog[context], context)

    def test_added_catalogs_are_complete(self):
        for locale in ("fr", "es", "pt_BR"):
            catalog = translations.read_po(ROOT / "translations" / f"{locale}.po")
            for key in self.template:
                with self.subTest(locale=locale, context=key[0]):
                    self.assertIn(key, catalog)
                    value, fuzzy = catalog[key]
                    self.assertTrue(value)
                    self.assertFalse(fuzzy)

    def test_catalog_and_package(self):
        translations.check()
        with tempfile.TemporaryDirectory() as directory:
            output = Path(directory) / "wordclock.plasmoid"
            translations.build(output)
            with zipfile.ZipFile(output) as archive:
                self.assertIsNone(archive.testzip())
                names = archive.namelist()
                self.assertIn("contents/ui/main.qml", names)
                self.assertIn("contents/ui/Strings.qml", names)
                self.assertIn("contents/ui/ClockFormatter.qml", names)
                self.assertFalse(any(name.startswith("package/") for name in names))
                plugin = json.loads(archive.read("metadata.json"))["KPlugin"]
                self.assertEqual(plugin["Name[de]"], "Präzise Wortuhr")
                self.assertEqual(plugin["Description[de]"], "Zeigt die aktuelle Uhrzeit in Worten an")
                self.assertEqual(plugin["Name[fr]"], "Horloge précise en toutes lettres")
                self.assertEqual(plugin["Description[fr]"], "Affiche l’heure actuelle en toutes lettres")
                self.assertEqual(plugin["Name[es]"], "Reloj preciso en palabras")
                self.assertEqual(plugin["Description[es]"], "Muestra la hora actual en palabras")
                self.assertEqual(plugin["Name[pt_BR]"], "Relógio preciso em palavras")
                self.assertEqual(plugin["Description[pt_BR]"], "Exibe a hora atual em palavras")
                domain = "plasma_applet_" + plugin["Id"]
                portuguese_mo = archive.read(f"contents/locale/pt_BR/LC_MESSAGES/{domain}.mo")
                portuguese = gettext.GNUTranslations(io.BytesIO(portuguese_mo))
                self.assertEqual(portuguese.pgettext("clock number 2", "Two"), "duas")
                self.assertEqual(portuguese.pgettext("clock minute number 2", "Two"), "dois")
                self.assertEqual(portuguese.pgettext("clock number 22", "Twenty-Two"), "vinte e duas")
                self.assertEqual(portuguese.pgettext("clock minute number 22", "Twenty-Two"), "vinte e dois")
                spanish_mo = archive.read(f"contents/locale/es/LC_MESSAGES/{domain}.mo")
                spanish = gettext.GNUTranslations(io.BytesIO(spanish_mo))
                self.assertEqual(spanish.pgettext("clock hour singular", "{number}"), "Es la {number}")
                self.assertEqual(spanish.pgettext("clock minute number 21", "Twenty-One"), "veintiún")
                self.assertEqual(spanish.pgettext("clock minute plural", "{number}"), "{number} minutos")
                french_mo = archive.read(f"contents/locale/fr/LC_MESSAGES/{domain}.mo")
                french = gettext.GNUTranslations(io.BytesIO(french_mo))
                self.assertEqual(french.pgettext("clock hour singular", "{number}"), "{number} heure")
                self.assertEqual(
                    french.pgettext("clock template half noon midnight", "Half past {current}"),
                    "Il est {current} et demi",
                )
                mo = archive.read(f"contents/locale/de/LC_MESSAGES/{domain}.mo")
                catalog = gettext.GNUTranslations(io.BytesIO(mo))
                self.assertEqual(
                    catalog.pgettext("clock template half", "Half past {current}"),
                    "halb {next}",
                )
                self.assertEqual(catalog.pgettext("clock relative noon", "Noon"), "Zwölf")
                self.assertEqual(catalog.pgettext("clock exact hour one", "One"), "Ein")
                self.assertEqual(catalog.pgettext("clock number 1", "One"), "Eins")
                self.assertEqual(
                    catalog.pgettext("clock template before", "{number} 'til {next}")
                    .replace("{number}", catalog.pgettext("clock number 1", "One"))
                    .replace("{next}", catalog.pgettext("clock relative noon", "Noon")),
                    "Eins vor Zwölf",
                )
                self.assertEqual(
                    catalog.pgettext("@option:check clock hour format", "Use 24-hour time"),
                    "24-Stunden-Format verwenden",
                )
                localedir = Path(directory) / "locale"
                installed = localedir / "de" / "LC_MESSAGES" / (domain + ".mo")
                installed.parent.mkdir(parents=True)
                installed.write_bytes(mo)
                regional = gettext.translation(domain, str(localedir), languages=["de_DE"])
                self.assertEqual(regional.pgettext("clock exact hour one", "One"), "Ein")
                fallback = gettext.translation(domain, str(localedir), languages=["fr"], fallback=True)
                self.assertEqual(fallback.pgettext("clock exact hour one", "One"), "One")


if __name__ == "__main__":
    unittest.main()
