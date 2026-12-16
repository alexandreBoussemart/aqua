"""Tests des vérifications avant déploiement (scripts/tools/check_deploy.py) : make test-python."""
import json
import os
import sys
import unittest

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..'))
sys.path.insert(0, os.path.join(ROOT, 'scripts', 'tools'))

import check_deploy  # noqa: E402

with open(os.path.join(ROOT, 'config', 'gpio.json')) as f:
    CONFIG = json.load(f)


class BootLinesTest(unittest.TestCase):
    def test_gpio_line_lists_every_relay_pin_sorted_like_the_cablage_page(self):
        lines = check_deploy.boot_lines(CONFIG)
        high = sorted(r['pin'] for r in CONFIG['relays'].values() if not r.get('active_low', True))
        low = sorted(r['pin'] for r in CONFIG['relays'].values() if r.get('active_low', True))
        self.assertIn('gpio=%s=op,dl' % ','.join(map(str, high)), lines)
        self.assertIn('gpio=%s=op,dh' % ','.join(map(str, low)), lines)   # module 8 relais (actif à l'état bas)
        self.assertIn('force_eeprom_read=0', lines)   # GPIO 0 et 1 servent d'entrées

    def test_missing_and_stale_lines(self):
        good = '\n'.join(['# --- AQUA', 'dtparam=watchdog=on'] + check_deploy.boot_lines(CONFIG))
        self.assertEqual(check_deploy.missing_lines(good, CONFIG), [])
        old = good.replace(check_deploy.boot_lines(CONFIG)[0], 'gpio=9,10,11=op,dl')
        self.assertEqual(check_deploy.missing_lines(old, CONFIG), [check_deploy.boot_lines(CONFIG)[0]])
        self.assertEqual(check_deploy.stale_gpio_lines(old, CONFIG), ['gpio=9,10,11=op,dl'])
        commented = good.replace('force_eeprom_read=0', '#force_eeprom_read=0')
        self.assertEqual(check_deploy.missing_lines(commented, CONFIG), ['force_eeprom_read=0'])


class GpioChangesTest(unittest.TestCase):
    def test_moved_added_and_removed_pins(self):
        old = {'inputs': {'cuve_osmose': 14, 'fuite': 7}, 'relays': {'nourrisseur': {'n': 14, 'pin': 12}}}
        new = {'inputs': {'cuve_osmose': 1}, 'relays': {'nourrisseur': {'n': 14, 'pin': 12},
                                                         'nourrisseur_coraux': {'n': 15, 'pin': 14}}}
        self.assertEqual(check_deploy.gpio_changes(old, new), [
            '~ entrée cuve_osmose : GPIO 14 → GPIO 1',
            '- entrée fuite : GPIO 7 (supprimé)',
            '+ relais nourrisseur_coraux (n° 15) : GPIO 14 (nouveau)',
        ])
        self.assertEqual(check_deploy.gpio_changes(new, new), [])
        inverse = {'inputs': {}, 'relays': {'nourrisseur': {'n': 14, 'pin': 12, 'active_low': True}}}
        self.assertEqual(check_deploy.gpio_changes({'inputs': {}, 'relays': {'nourrisseur': {'n': 14, 'pin': 12, 'active_low': False}}}, inverse),
                         ['~ relais nourrisseur (n° 14) : actif à l\'état haut → actif à l\'état bas'])


if __name__ == '__main__':
    unittest.main()
