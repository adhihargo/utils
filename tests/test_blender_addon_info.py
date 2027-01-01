import unittest
from io import BytesIO

from blender_addon_info import extract_bl_info


class BlenderMetadataTests(unittest.TestCase):
    def test_nested_defaults_before_metadata(self):
        source = (
            b'options = {"view": {"size": 512}}\n'
            b'bl_info = {"name": "Preview", "version": (2, 0, 1)}\n'
        )
        self.assertEqual(extract_bl_info(BytesIO(source)), {"name": "Preview", "version": (2, 0, 1)})

    def test_metadata_ends_at_matching_brace(self):
        source = (
            b'bl_info = {\n'
            b'    "extra": {"nested": {"label": "}"}},\n'
            b'    "author": "Artist",\n'
            b'}\n'
            b'other = {"name": "Unrelated"}\n'
        )
        self.assertEqual(extract_bl_info(BytesIO(source)), {"author": "Artist"})

    def test_unrelated_dictionaries_are_not_metadata(self):
        with self.assertLogs(level="ERROR"):
            self.assertEqual(extract_bl_info(BytesIO(b'data = {"a": {"name": "Other"}}\n')), {})

    def test_does_not_evaluate_calls_in_metadata(self):
        with self.assertLogs(level="ERROR"):
            self.assertEqual(extract_bl_info(BytesIO(b'bl_info = {"name": str(123)}\n')), {})
