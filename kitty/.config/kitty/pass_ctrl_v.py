import re

from kittens.tui.handler import result_handler
from kitty.key_encoding import KeyEvent, parse_shortcut

EMACS_RE = re.compile(r'emacs', re.I)


def is_window_emacs(window):
    fp = window.child.foreground_processes
    return any(EMACS_RE.search(p['cmdline'][0] if p['cmdline'] else '') for p in fp)


def encode_key_mapping(window, key_mapping):
    mods, key = parse_shortcut(key_mapping)
    event = KeyEvent(
        mods=mods,
        key=key,
        shift=bool(mods & 1),
        alt=bool(mods & 2),
        ctrl=bool(mods & 4),
        super=bool(mods & 8),
        hyper=bool(mods & 16),
        meta=bool(mods & 32),
    ).as_window_system_event()
    return window.encoded_key(event)


def main(args):
    pass


@result_handler(no_ui=True)
def handle_result(args, result, target_window_id, boss):
    window = boss.window_id_map.get(target_window_id)
    if window is None:
        return
    if is_window_emacs(window):
        window.write_to_child(encode_key_mapping(window, 'ctrl+v'))
    else:
        boss.paste_from_clipboard()
