#!/usr/bin/env python3
"""Vérifications avant `make deploy` (lancé sur le Mac, avant `make pi-deploy` sur le Pi).

1. /boot/firmware/config.txt du Pi contient les lignes `gpio=…=op,dl` / `op,dh` attendues par config/gpio.json (relais au repos
   dès la mise sous tension, même calcul que GpioWiring::bootConfig) et `force_eeprom_read=0` si GPIO 0 / 1 servent
   d'entrées. Sinon : déploiement refusé, lignes à mettre affichées.
2. Le brochage (config/gpio.json) change entre le code du Pi et celui qu'on déploie : liste des changements et
   confirmation « oui » demandée (le câblage doit être refait AVANT : ex. le flotteur de la cuve passé de la broche 8
   à la broche 28, sinon la sortie du relais 15 serait court-circuitée).

Usage : python3 scripts/tools/check_deploy.py pi@192.168.1.16 myreefpi
Passer outre (à vos risques) : SKIP_DEPLOY_CHECKS=1 make deploy
"""
import json
import os
import subprocess
import sys

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..'))
SEP = '---MYREEFPI-SEP---'


def boot_lines(cfg):
    """Lignes `gpio=` attendues (comme GpioWiring::bootConfig) + force_eeprom_read=0 si GPIO 0 / 1 sont utilisés."""
    levels = {}
    for relay in cfg['relays'].values():
        levels.setdefault('dh' if relay.get('active_low', True) else 'dl', []).append(relay['pin'])
    lines = ['gpio=%s=op,%s' % (','.join(str(p) for p in sorted(pins)), level) for level, pins in levels.items()]
    if any(pin in (0, 1) for pin in cfg['inputs'].values() if isinstance(pin, int)):
        lines.append('force_eeprom_read=0')
    return lines


def missing_lines(config_txt, cfg):
    """Lignes attendues absentes de config.txt (lignes commentées ignorées)."""
    present = {line.strip() for line in config_txt.splitlines() if line.strip() and not line.strip().startswith('#')}
    return [line for line in boot_lines(cfg) if line not in present]


def stale_gpio_lines(config_txt, cfg):
    """Anciennes lignes `gpio=…=op,…` encore actives qui ne correspondent plus au brochage."""
    wanted = set(boot_lines(cfg))
    return [line.strip() for line in config_txt.splitlines()
            if line.strip().startswith('gpio=') and '=op,' in line and line.strip() not in wanted]


def _pins(cfg):
    out = {}
    for name, pin in cfg.get('inputs', {}).items():
        if isinstance(pin, int):
            out['entrée ' + name] = pin
    for name, relay in cfg.get('relays', {}).items():
        out['relais %s (n° %s)' % (name, relay.get('n', '?'))] = relay['pin']
    return out


def gpio_changes(old, new):
    """Différences de brochage (BCM) entre deux gpio.json : liste de phrases."""
    a, b = _pins(old), _pins(new)
    changes = []
    for key in sorted(set(a) | set(b)):
        if key not in a:
            changes.append('+ %s : GPIO %d (nouveau)' % (key, b[key]))
        elif key not in b:
            changes.append('- %s : GPIO %d (supprimé)' % (key, a[key]))
        elif a[key] != b[key]:
            changes.append('~ %s : GPIO %d → GPIO %d' % (key, a[key], b[key]))
    # sens de commande d'un relais (module actif à l'état haut / bas) : le module branché doit correspondre
    for name in sorted(set(old.get('relays', {})) & set(new.get('relays', {}))):
        lo_a = old['relays'][name].get('active_low', True)
        lo_b = new['relays'][name].get('active_low', True)
        if lo_a != lo_b:
            sens = lambda lo: 'actif à l\'état bas' if lo else 'actif à l\'état haut'
            changes.append('~ relais %s (n° %s) : %s → %s' % (name, new['relays'][name].get('n', '?'), sens(lo_a), sens(lo_b)))
    return changes


def _local_gpio():
    """gpio.json du commit local (ce qui sera déployé), sinon le fichier."""
    try:
        out = subprocess.run(['git', '-C', ROOT, 'show', 'HEAD:config/gpio.json'], capture_output=True, text=True, check=True)
        return json.loads(out.stdout)
    except (subprocess.CalledProcessError, ValueError):
        with open(os.path.join(ROOT, 'config', 'gpio.json')) as f:
            return json.load(f)


def main(argv):
    if os.environ.get('SKIP_DEPLOY_CHECKS') == '1':
        print('⚠ Vérifications avant déploiement sautées (SKIP_DEPLOY_CHECKS=1).')
        return 0
    if len(argv) != 3:
        print(__doc__)
        return 2
    host, pi_dir = argv[1], argv[2]
    remote = "cat /boot/firmware/config.txt; echo %s; cd %s && git show HEAD:config/gpio.json" % (SEP, pi_dir)
    res = subprocess.run(['ssh', '-o', 'ConnectTimeout=10', host, remote], capture_output=True, text=True)
    if SEP not in res.stdout:
        print('Lecture impossible sur le Pi (%s) : %s' % (host, res.stderr.strip() or 'pas de réponse'))
        return 1
    config_txt, pi_gpio_txt = res.stdout.split(SEP + '\n', 1)
    new = _local_gpio()
    ok = True

    missing = missing_lines(config_txt, new)
    if missing:
        ok = False
        print('✗ /boot/firmware/config.txt du Pi n\'a pas les lignes attendues par config/gpio.json :')
        for line in missing:
            print('    ' + line)
        for line in stale_gpio_lines(config_txt, new):
            print('  à remplacer (ancien brochage) : ' + line)
        print('  → sur le Pi : sudo nano /boot/firmware/config.txt (bloc « # --- AQUA »), puis sudo reboot.')
        print('    (Ligne aussi affichée sur la page Câblage › Câblage GPIO.)')

    try:
        old = json.loads(pi_gpio_txt)
    except ValueError:
        old = None
    changes = gpio_changes(old, new) if old else []
    if changes:
        print('⚠ Le brochage change par rapport au code du Pi :')
        for c in changes:
            print('    ' + c)
        print('  Le câblage doit correspondre AVANT le déploiement (page Câblage du nouveau code).')

    if not ok:
        print('Déploiement annulé. (Passer outre : SKIP_DEPLOY_CHECKS=1 make deploy)')
        return 1
    if changes:
        if not sys.stdin.isatty():
            print('Confirmation impossible sans terminal : déploiement annulé.')
            return 1
        answer = input('Câblage refait selon ce brochage ? Tape « oui » pour déployer : ').strip().lower()
        if answer != 'oui':
            print('Déploiement annulé.')
            return 1
    print('✓ config.txt et brochage vérifiés.')
    return 0


if __name__ == '__main__':
    sys.exit(main(sys.argv))
