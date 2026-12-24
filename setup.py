"""Install the desktop profile from a full checkout, as the desktop user."""
import argparse
import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile

home = Path.home()
repo = Path(__file__).resolve().parent
paths = (repo / 'install-paths.txt').read_text().splitlines()
shell = '.config/quickshell/jangir-Shell'
venv = '.local/state/quickshell/.venv'
extras = {
    '.local/share/fonts/MaterialSymbolsRounded.ttf': shell + '/assets/fonts/MaterialSymbolsRounded.ttf',
    '.local/state/quickshell/user/generated/terminal': shell + '/scripts/colors/terminal',
}
backups = home / '.local/state/desktop-backups'


def move(src, dest):
    dest.parent.mkdir(parents=True, exist_ok=True)
    shutil.move(str(src), str(dest))


def restore(folder):
    # Only accept paths this installer manages. Keep the displaced version too.
    names = json.loads((folder / 'installed.json').read_text())
    if not set(names) <= set(paths + list(extras) + [venv]):
        raise ValueError('Unrecognized backup entries')
    displaced = folder / 'replaced'
    displaced.mkdir()
    for name in reversed(names):
        target = home / name
        saved = folder / 'original' / name
        if os.path.lexists(target):
            move(target, displaced / name)
        if os.path.lexists(saved):
            move(saved, target)
    print('Restored previous profile. Displaced files:', displaced)


def prepare(stage):
    for name, source in {**dict.fromkeys(paths), **extras}.items():
        src = repo / (source or name)
        dst = stage / name
        dst.parent.mkdir(parents=True, exist_ok=True)
        if src.is_dir():
            shutil.copytree(src, dst, symlinks=True, ignore=shutil.ignore_patterns('.git', '__pycache__'))
        else:
            shutil.copy2(src, dst)
    hypr = stage / '.config/hypr'
    for filename in ['monitors.lua', 'hyprland.conf']:
        (hypr / filename).unlink(missing_ok=True)
    current = home / '.config/hypr/monitors.lua'
    if current.is_file():
        shutil.copy2(current, hypr / 'monitors.lua')
    idle = hypr / 'hypridle.conf'
    idle.write_text(idle.read_text().replace('/home/jangir/', str(home) + '/'))
    for desktop in ("local.jangir.Downloads.desktop", "cache-panel.desktop", "org.gnome.Showtime.desktop"):
        launcher = stage / ".local/share/applications" / desktop
        launcher.write_text(launcher.read_text().replace("/home/jangir/", str(home) + "/"))
    wall = str(home / shell / 'assets/images/default_wallpaper.png')
    colors = hypr / 'hyprlock/colors.conf'
    colors.write_text(''.join('$background_image = ' + wall + '\n' if line.startswith('$background_image =') else line
                              for line in colors.read_text().splitlines(True)))
    config = stage / '.config/jangir-Shell/config.json'
    data = json.loads(config.read_text())
    data['background'].update(wallpaperPath=wall, thumbnailPath=wall)
    data['profile'].update(avatarPath=str(home / 'Pictures'), avatarPicture='')
    data['sidebar']['bannerImage'] = ''
    for section in data.values():
        if isinstance(section, dict) and section.get('savePath') == '/home/jangir/Videos':
            section['savePath'] = str(home / 'Videos')
    config.write_text(json.dumps(data, indent=4) + '\n')


def install(deps):
    backups.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(dir=backups) as tmp:
        stage = Path(tmp)
        prepare(stage)
        names = paths + list(extras)
        if deps:
            envs = home / '.local/share/desktop-python'
            envs.mkdir(parents=True, exist_ok=True)
            env = Path(tempfile.mkdtemp(dir=envs))
            subprocess.run(['uv', 'venv', '--python', '/usr/bin/python', '--system-site-packages', env], check=True)
            subprocess.run(['uv', 'pip', 'install', '--python', env / 'bin/python',
                            '-r', repo / 'requirements.txt'], check=True)
            (stage / venv).symlink_to(env)
            names.append(venv)
        for name in names:
            if repo.is_relative_to((home / name).resolve()):
                raise SystemExit('Move the checkout outside the managed profile before installing.')
        folder = Path(tempfile.mkdtemp(prefix='desktop-', dir=backups))
        print('Backup:', folder, flush=True)
        done = []
        manifest = folder / 'installed.json'
        manifest.write_text('[]')
        try:
            for name in names:
                target = home / name
                if os.path.lexists(target):
                    move(target, folder / 'original' / name)
                done.append(name)
                manifest.write_text(json.dumps(done))
                move(stage / name, target)
            for name in ['.local/share/screentime', 'Pictures/Wallpapers', 'Videos']:
                (home / name).mkdir(parents=True, exist_ok=True)
        except BaseException:
            restore(folder)
            raise
    print('Installed. Start a fresh Hyprland session. Restore with ./install.sh --restore', folder)


if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('--deps', action='store_true')
    parser.add_argument('--restore', type=Path)
    args = parser.parse_args()
    if not os.getuid():
        raise SystemExit('Run as your desktop user')
    if args.restore:
        restore(args.restore.resolve())
    else:
        install(args.deps)
