;; Must be set before evil loads at all, even transitively via package install
(setq evil-want-integration t)
(setq evil-want-keybinding nil)

;; package.el + MELPA
(require 'package)
(add-to-list 'package-archives '("melpa" . "https://melpa.org/packages/"))
(package-initialize)
(unless package-archive-contents
  (package-refresh-contents))

(dolist (pkg '(evil evil-collection))
  (unless (package-installed-p pkg)
    (package-install pkg)))

;; Evil mode — vim-native bindings (C-v is visual-block, not paste;
;; matches evil-collection's expectations, not the neovim C-v remap)
(require 'evil)
(evil-mode 1)

(require 'evil-collection)
(evil-collection-init)
