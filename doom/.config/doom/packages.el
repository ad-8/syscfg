;; -*- no-byte-compile: t; -*-
;;; $DOOMDIR/packages.el

;; To install a package with Doom you must declare them here and run 'doom sync'
;; on the command line, then restart Emacs for the changes to take effect -- or
;; use 'M-x doom/reload'.


;; To install SOME-PACKAGE from MELPA, ELPA or emacsmirror:
;; (package! some-package)

;; To install a package directly from a remote git repo, you must specify a
;; `:recipe'. You'll find documentation on what `:recipe' accepts here:
;; https://github.com/radian-software/straight.el#the-recipe-format
;; (package! another-package
;;   :recipe (:host github :repo "username/repo"))

;; If the package you are trying to install does not contain a PACKAGENAME.el
;; file, or is located in a subdirectory of the repo, you'll need to specify
;; `:files' in the `:recipe':
;; (package! this-package
;;   :recipe (:host github :repo "username/repo"
;;            :files ("some-file.el" "src/lisp/*.el")))

;; If you'd like to disable a package included with Doom, you can do so here
;; with the `:disable' property:
;; (package! builtin-package :disable t)

;; You can override the recipe of a built in package without having to specify
;; all the properties for `:recipe'. These will inherit the rest of its recipe
;; from Doom or MELPA/ELPA/Emacsmirror:
;; (package! builtin-package :recipe (:nonrecursive t))
;; (package! builtin-package-2 :recipe (:repo "myfork/package"))

;; Specify a `:branch' to install a package from a particular branch or tag.
;; This is required for some packages whose default branch isn't 'master' (which
;; our package manager can't deal with; see radian-software/straight.el#279)
;; (package! builtin-package :recipe (:branch "develop"))

;; Use `:pin' to specify a particular commit to install.
;; (package! builtin-package :pin "1a2b3c4d5e")


;; Doom's packages are pinned to a specific commit and updated from release to
;; release. The `unpin!' macro allows you to unpin single packages...
;; (unpin! pinned-package)
;; ...or multiple packages
;; (unpin! pinned-package another-pinned-package)
;; ...Or *all* packages (NOT RECOMMENDED; will likely break things)
;; (unpin! t)

(package! dired-preview)
(package! fzf)
(unless ax/openbsd-p
  (package! lsp-treemacs)
  (package! ox-twbs)) ;; export your Org files to Bootstrap-styled HTML
(package! tldr)
(unless ax/openbsd-p (package! devdocs))
(package! rainbow-delimiters)
(package! gotham-theme)
(unless ax/openbsd-p
  (package! catppuccin-theme)
  (package! solarized-theme)

  (package! doric-themes)
  (package! tron-legacy-theme))

(when (modulep! :lang janet)
  (package! ajrepl
    :recipe (:type git :host github :repo "sogaiu/ajrepl"
             :files (:defaults ("ajrepl/" "ajrepl/*")))))

(unless ax/openbsd-p (package! org-caldav))

(package! denote)

(package! tmr)

(package! elisp-autofmt)

(unless ax/openbsd-p
  (package! cljbang
    :recipe (:host github :repo "borkdude/cljbang.el")))

(unless ax/openbsd-p (package! gleam-ts-mode))

;; TODO: drop once Doom pins evil-snipe at ca8ff48 or newer. Doom's pin d814805
;; makes s/f/t snipe in every buffer, magit included (evil-snipe #103).
(package! evil-snipe :pin "ca8ff482f5a991c0bc3f56fea2b713ed030a4430")
