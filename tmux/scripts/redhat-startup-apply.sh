#!/bin/bash
# Registered as a session-created hook (see .tmux.statusbar.conf) so it fires
# after peacock's own session-created hook, deterministically, instead of
# racing it with a sleep. Guards on @redhat_startup_applied so it only ever
# does anything the first time it fires, not on every later session-created
# event for the rest of the server's life.
if [ -z "$(tmux show-option -gqv @redhat_startup_applied)" ]; then
    tmux set-option -g @redhat_startup_applied 1
    tmux source-file "$TMUX_DOTFILES_DIR/.tmux.redhat-status.conf"
fi
