import os
import sys
import unittest
from pathlib import Path
from tempfile import TemporaryDirectory
from unittest.mock import patch

from src.core import config
from src.utils import helpers


@unittest.skipUnless(sys.platform == 'darwin', 'macOS only')
class MacTests(unittest.TestCase):
    def setUp(self):
        home = TemporaryDirectory()
        self.addCleanup(home.cleanup)
        env = patch.dict(os.environ, HOME=home.name)
        env.start()
        self.addCleanup(env.stop)
        self.root = Path.home() / 'Library/Containers/com.tencent.qq/Data/Library/Application Support/QQ'
        self.account = 'nt_qq_' + 'a' * 32

    def test_missing(self):
        (self.root / self.account).mkdir(parents=True)
        self.assertIsNone(config.detect_tencent_files_path())

    def test_sandbox(self):
        data = self.root / self.account / 'nt_data'
        (data / 'Emoji').mkdir(parents=True)
        (self.root / 'cache').mkdir()
        self.assertEqual(config.detect_tencent_files_path(), str(self.root))
        self.assertEqual(config.get_numeric_subdirectories(self.root), [self.account])
        self.assertEqual(config.get_emoji_root(self.root, self.account), data / 'Emoji')
        self.assertEqual(config.get_category_path(self.root, self.account, 'pic'), data / 'Pic')

    def test_fallback(self):
        root = Path.home() / 'Library/Application Support/QQ'
        (root / self.account / 'nt_data/Emoji').mkdir(parents=True)
        self.assertEqual(config.detect_tencent_files_path(), str(root))

    def test_settings(self):
        folder = Path(helpers.get_app_data_dir())
        self.assertTrue(folder.is_dir())
        self.assertEqual(folder.parent, Path.home() / 'Library/Application Support')

    @patch('subprocess.Popen')
    def test_finder(self, popen):
        helpers.open_in_file_manager(self.root)
        popen.assert_called_once_with(['open', str(self.root)])
        helpers.reveal_in_file_manager(self.root)
        popen.assert_called_with(['open', '-R', str(self.root)])
