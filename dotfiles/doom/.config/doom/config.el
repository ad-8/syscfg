;;; $DOOMDIR/config.el -*- lexical-binding: t; -*-

(setq abbrev-file-name "~/sync/emacs/abbrev_defs")
(setq save-abbrevs 'silently)

(setq bookmark-default-file
      (expand-file-name "~/sync/emacs/bookmark-default-file"))

(setq bookmark-save-flag 1)

(setq calendar-week-start-day 1)
(setq system-time-locale "C")

(set-popup-rule! "^\\*eww" :size 0.8 :quit t)
(setq browse-url-browser-function #'eww-browse-url)

;; doom doctor suggestions
(setq shell-file-name "/bin/ksh")
(setq-default explicit-shell-file-name (getenv "SHELL"))

;; get rid of the delay after executing delete-pair
(setq delete-pair-blink-delay 0.1)

(after! dirvish
  (setq dirvish-hide-details t
        dirvish-preview-dired-sync-omit t))

(after! dired-x
  (setq dired-omit-files (concat dired-omit-files "\\|\\`[.]")
        dired-omit-size-limit nil)
  (define-key dired-mode-map [remap dired-omit-mode] #'ax/dired-toggle-omit))

(defvar ax/dired-omit-enabled t
  "Non-nil means hide files that match Dired's omit rules in this session.")

(defvar ax/dired-last-visited-buffer nil
  "Dired buffer last selected, or nil when another mode was selected.")

(defun ax/dired-special-listing-p ()
  "Return non-nil for listings the session-wide toggle skips.
These include Find Dired, Locate, Dirvish fd, and Virtual Dired."
  (or (and (local-variable-p 'dired-sort-inhibit) dired-sort-inhibit)
      (derived-mode-p 'locate-mode)
      (eq revert-buffer-function #'dired-virtual-revert)
      (alist-get :fd-info (bound-and-true-p dirvish--props))))

(defun ax/dired-remember-subtree-marks ()
  "Return a hash table of marks and deletion flags in expanded subtrees.
Each entry maps a full file name to its mark character."
  (let ((marks (make-hash-table :test #'equal)))
    (save-excursion
      (goto-char (point-min))
      (while (re-search-forward dired-re-mark nil t)
        (when-let* ((inside (get-char-property (line-beginning-position)
                                              'dired-subtree-name))
                    (file (dired-get-filename nil t)))
          (puthash file (preceding-char) marks))))
    marks))

(defun ax/dired-restore-subtree-marks (marks)
  "Put saved MARKS back on the files in rebuilt Dirvish subtrees.
MARKS maps full file names to mark characters."
  (let ((inhibit-read-only t))
    (save-excursion
      (goto-char (point-min))
      (while (not (eobp))
        (when-let* ((inside (get-char-property (point) 'dired-subtree-name))
                    (file (dired-get-filename nil t))
                    (mark (gethash file marks)))
          (subst-char-in-region (point) (1+ (point)) (char-after) mark))
        (forward-line 1)))))

(defun ax/dired-sync-omit ()
  "Apply the session's visibility setting to the current Dired listing.
Report an error if the listing cannot be updated."
  (when (derived-mode-p 'dired-mode)
    (require 'dired-x)
    (unless (or (ax/dired-special-listing-p)
                (eq dired-omit-mode ax/dired-omit-enabled))
      (let ((buffer (current-buffer))
            (name (buffer-name))
            (previous dired-omit-mode))
        (condition-case err
            (let ((marks (and (not ax/dired-omit-enabled)
                              (bound-and-true-p dirvish-subtree--overlays)
                              (ax/dired-remember-subtree-marks))))
              (dired-omit-mode (if ax/dired-omit-enabled 1 -1))
              ;; Dired restores marks before Dirvish reinserts the subtrees.
              (when (and marks (not (hash-table-empty-p marks)))
                (ax/dired-restore-subtree-marks marks)))
          ((error quit)
           (when (buffer-live-p buffer)
             (with-current-buffer buffer
               (setq dired-omit-mode previous)
               (force-mode-line-update)))
           (if (eq (car err) 'quit)
               (signal (car err) (cdr err))
             (message "Could not update hidden files in %s (%s)"
                      name (error-message-string err)))))))))

(defun ax/dired-sync-omit-on-entry ()
  "Apply the session setting when the selected window enters a Dired buffer."
  (with-current-buffer (window-buffer (selected-window))
    (let ((listing (and (derived-mode-p 'dired-mode) (current-buffer))))
      (unless (eq listing ax/dired-last-visited-buffer)
        (setq ax/dired-last-visited-buffer listing)
        (when listing
          ;; A quit escaping this hook would make Emacs remove it.
          (condition-case nil
              (ax/dired-sync-omit)
            (quit nil)))))))

(defun ax/dired-toggle-omit ()
  "Show or hide files that match Dired's omit rules.
In ordinary directory listings, update the current buffer and apply the
setting to other listings as you visit them.  In search results or
Virtual Dired, toggle only this buffer."
  (interactive)
  (if (ax/dired-special-listing-p)
      (call-interactively #'dired-omit-mode)
    (setq ax/dired-omit-enabled (not ax/dired-omit-enabled))
    (ax/dired-sync-omit)))

(defun ax/wdired-revert-with-session-omit (revert &rest args)
  "Refresh Wdired using the session's visibility setting.
For ordinary listings, apply the setting before calling REVERT with ARGS.
Restore the buffer's previous setting if refresh fails or is canceled."
  (if (ax/dired-special-listing-p)
      (apply revert args)
    (let ((buffer (current-buffer))
          (previous dired-omit-mode)
          completed)
      (setq dired-omit-mode ax/dired-omit-enabled)
      (unwind-protect
          (prog1 (apply revert args)
            (setq completed t))
        (unless completed
          (when (buffer-live-p buffer)
            (with-current-buffer buffer
              (setq dired-omit-mode previous)
              (force-mode-line-update))))))))

;; Replace Doom's hook, which always enables omission in new buffers.
(remove-hook 'dired-mode-hook #'dired-omit-mode)
(add-hook 'dired-mode-hook #'ax/dired-sync-omit)
(add-hook 'post-command-hook #'ax/dired-sync-omit-on-entry)

(after! wdired
  (advice-add 'wdired-revert :around #'ax/wdired-revert-with-session-omit))

(after! doc-view
  (setq doc-view-resolution 200))

(use-package! denote
  :hook (dired-mode . denote-dired-mode)
  :config
  (setq denote-directory (expand-file-name "~/org/notes/"))
  (denote-rename-buffer-mode 1))

(setq image-dired-thumb-size 128)

(setq image-dired-external-viewer "nsxiv")

;; https://protesilaos.com/emacs/dired-preview
(setq dired-preview-delay 0.1) ;; default 0.7

(defface ax/dirvish-modeline '((t))
  "Laid over dirvish's modeline segments; empty unless a theme sets it.")

(defun ax/dirvish-ml-face (str)
  (when (stringp str) (add-face-text-property 0 (length str) 'ax/dirvish-modeline nil str))
  str)

(after! dirvish
  (dolist (seg (append (plist-get dirvish-mode-line-format :left)
                       (plist-get dirvish-mode-line-format :right)))
    (advice-add (intern (format "dirvish-%s-ml" seg)) :filter-return #'ax/dirvish-ml-face)))

(setenv "FZF_DEFAULT_COMMAND" "fd -u")
(use-package! fzf
  :config
  (setq fzf/window-height 35))

(after! projectile
  (setq projectile-enable-caching nil))

(defun ax/tmr-notify-send (timer)
  "Announce finished TIMER via notify-send.
Fall back to `tmr-notification-notify' if notify-send is unavailable."
  (if (executable-find "notify-send")
      (call-process "notify-send" nil 0 nil
                    "-a" "Emacs TMR"
                    "-u" (symbol-name tmr-notification-urgency)
                    "TMR May Ring"
                    (or (tmr--timer-description timer) "Time is up!"))
    (tmr-notification-notify timer)))

(defun ax/tmr-sound-play (orig &rest args)
  "Play `tmr-sound-file' with mpv when ffplay is missing, else call ORIG."
  (if (or (executable-find "ffplay") (not (executable-find "mpv")))
      (apply orig args)
    (when-let* ((sound (and tmr-sound-file (expand-file-name tmr-sound-file)))
                ((file-exists-p sound)))
      (call-process "mpv" nil 0 nil "--no-video" "--really-quiet" sound))))

(use-package! tmr
  :defer t
  :init
  (define-key global-map (kbd "C-c t") #'tmr-prefix-map)
  :config
  (setq tmr-sound-file (expand-file-name "~/sync/emacs/alarm.ogg")
        tmr-notification-urgency 'critical)
  (remove-hook 'tmr-timer-finished-functions #'tmr-notification-notify)
  (add-hook 'tmr-timer-finished-functions #'ax/tmr-notify-send)
  (advice-add 'tmr-sound-play :around #'ax/tmr-sound-play))

(after! lsp-mode
  (setq lsp-ui-doc-enable t
        lsp-ui-doc-show-with-cursor t
        lsp-ui-doc-position 'top))  ; Position pop-up at top of window

(when (modulep! :lang janet)
  (after! lsp-mode
    (add-to-list 'lsp-language-id-configuration '(janet-mode . "janet"))
    (add-to-list 'lsp-language-id-configuration '(janet-ts-mode . "janet"))
    (lsp-register-client
     (make-lsp-client
      :new-connection (lsp-stdio-connection "janet-lsp")
      :activation-fn (lsp-activate-on "janet")
      :server-id 'janet-lsp)))

  (add-hook! '(janet-mode-local-vars-hook janet-ts-mode-local-vars-hook)
             :append #'lsp!)

  (use-package! ajrepl
    :hook ((janet-mode janet-ts-mode) . ajrepl-interaction-mode)))

(when (modulep! :lang janet)
  (defvar ax/janetdocs-file (file-name-concat doom-cache-dir "janetdocs.json"))
  (defvar ax/janetdocs--table nil)

  (defun ax/janetdocs-refresh ()
    "Download all examples from janetdocs.org."
    (interactive)
    (let ((tmp (make-temp-file "janetdocs" nil ".json")))
      (unwind-protect
          (progn
            (url-copy-file "https://janetdocs.org/export.json" tmp t)
            (with-temp-buffer
              (insert-file-contents tmp)
              (unless (vectorp (json-parse-buffer))
                (error "janetdocs: unexpected export format")))
            (rename-file tmp ax/janetdocs-file t)
            (setq ax/janetdocs--table nil)
            (message "janetdocs: examples downloaded"))
        (when (file-exists-p tmp)
          (delete-file tmp)))))

  (defun ax/janetdocs--table ()
    (unless ax/janetdocs--table
      (unless (file-exists-p ax/janetdocs-file)
        (ax/janetdocs-refresh))
      (let ((table (make-hash-table :test #'equal)))
        (with-temp-buffer
          (insert-file-contents ax/janetdocs-file)
          (seq-doseq (entry (nreverse (json-parse-buffer)))
            (push entry (gethash (gethash "binding-name" entry) table))))
        (setq ax/janetdocs--table table)))
    ax/janetdocs--table)

  (defun ax/janetdocs--fontify (code)
    (with-temp-buffer
      (insert (string-trim (string-replace "\r" "" code)))
      (delay-mode-hooks (janet-mode))
      (font-lock-ensure)
      (buffer-string)))

  (defun ax/janetdocs-examples (symbol)
    "Show the janetdocs.org examples for SYMBOL."
    (interactive
     (list (or (thing-at-point 'symbol t)
               (read-string "Janet symbol: "))))
    (if-let* ((entries (gethash symbol (ax/janetdocs--table))))
        (with-help-window "*janetdocs*"
          (with-current-buffer standard-output
            (insert (propertize symbol 'face 'bold) "\n\n"
                    (string-trim (gethash "binding-docstring" (car entries)) "\n+")
                    "\n")
            (dolist (entry entries)
              (insert "\n" (propertize (make-string 60 ?─) 'face 'shadow) "\n\n"
                      (ax/janetdocs--fontify (gethash "example" entry)) "\n\n"
                      (propertize (concat "by " (gethash "gh-username" entry))
                                  'face 'shadow)
                      "\n"))))
      (message "janetdocs: no examples for %s, showing the docs" symbol)
      (+lookup/documentation symbol)))

  (set-popup-rule! "^\\*janetdocs\\*" :slot 2 :vslot -8 :size 0.42 :select t)

  (map! :after janet-mode
        :map janet-mode-map
        :localleader
        "k" #'ax/janetdocs-examples)

  (map! :after janet-ts-mode
        :map janet-ts-mode-map
        :localleader
        "k" #'ax/janetdocs-examples))

(after!
 consult
 (consult-customize
  consult-theme :preview-key '(:debounce 0.2 any)
  consult-ripgrep
  consult-git-grep
  consult-grep
  consult-man
  consult-bookmark
  consult-recent-file
  consult-xref
  ;; :preview-key "M-."
  :preview-key '(:debounce 0.4 any)))

(setq doom-font (font-spec :family "Hack Nerd Font" :size 16))

(setq doom-theme 'gotham)

(custom-theme-set-faces!
 'gotham
 '(org-agenda-done :foreground "#245361"))

(custom-theme-set-faces!
 'gotham
 '(org-habit-alert-face   :background "#edb443" :foreground "#0c1014")
 '(org-habit-ready-face   :background "#2aa889" :foreground "#0c1014")
 '(org-habit-overdue-face :background "#c23127" :foreground "#d3ebe9")
 '(org-habit-clear-face   :background "#195466" :foreground "#d3ebe9"))

(custom-theme-set-faces!
 'gotham
 '(org-headline-done :foreground "#245361"))

;; This determines the style of line numbers in effect. If set to `nil', line
;; numbers are disabled. For relative line numbers, set this to `relative'.
(setq display-line-numbers-type 'relative)

;; (setq elfeed-db-directory (expand-file-name "~/sync/emacs/elfeed"))

(after! elfeed
  (setq-default elfeed-search-filter "@3-days-ago +unread"))

(after! elfeed-show
  (map! :map elfeed-show-mode-map
        :n "q" #'+rss/delete-pane))

(add-to-list 'default-frame-alist '(alpha-background . 87))

(defvar vertico-preselect)

(defun ax/set-background-opacity ()
  "Set the selected frame's background opacity as a whole percentage."
  (interactive)
  (let* ((vertico-preselect 'prompt)
         (input (completing-read "Background opacity (0–100, empty to keep): "
                                 '("80" "90" "95" "97" "100"))))
    (unless (string-empty-p input)
      (let ((opacity (and (string-match-p "\\`[0-9]+\\'" input)
                          (string-to-number input))))
        (unless (and opacity (<= opacity 100))
          (user-error "Opacity must be a whole number from 0 to 100"))
        (set-frame-parameter nil 'alpha-background opacity)
        (message "Background opacity set to %d%%" opacity)))))

(defun ax/git-count-commits ()
  "Show how many commits HEAD has."
  (interactive)
  (message "Number of commits: %s"
           (string-trim (shell-command-to-string "git rev-list --count HEAD"))))

(defun ax/org-fold-all-list-items ()
  "Fold every plain-list item in the current Org buffer."
  (interactive)
  (save-excursion
    (goto-char (point-min))
    (while (re-search-forward (org-item-beginning-re) nil t)
      (forward-line 0)
      (if (org-at-item-p)
          (let* ((struct (org-list-struct))
                 (end (org-list-get-bottom-point struct)))
            (dolist (item (org-list-get-all-items
                           (point) struct (org-list-prevs-alist struct)))
              (org-list-set-item-visibility item struct 'folded))
            (goto-char end))
        (forward-line 1)))))

(defun ax/toggle-dashboard ()
  (interactive)
  (if (string= (buffer-name) "*doom*")
      (switch-to-buffer (other-buffer (current-buffer) t))
    (switch-to-buffer "*doom*")))

(map! :leader
      :desc "Toggle line comment" "-" #'comment-line)

(map! :leader
      :prefix "w"
      :desc "Horizontal split" "z" #'evil-window-split)

(map! :leader
      (:prefix-map ("j" . "ax custom binds")
       ;; non-nested
       (:desc "agenda for today" "a" #'ax/agenda-today)
       (:desc "org-capture" "j" #'org-capture)
       (:desc "toggle the calm doom buffer" "k" #'ax/toggle-dashboard)
       (:desc "Toggle Dired Preview (global)" "p" #'dired-preview-global-mode)
       (:desc "open scratch buffer" "s" #'doom/open-scratch-buffer)
       (:desc "winner-undo" "u" #'winner-undo)
       (:desc "winner-redo" "U" #'winner-redo)
       (:desc "show amount of git commits" "#" #'ax/git-count-commits)
       (:desc "visually select a window" "w" #'ace-window)
       ;; nested
       (:prefix ("d" . "dirvish / delete")
        :desc "dirvish-fd" "f" #'dirvish-fd
        :desc "dired-do-kill-lines" "k" #'dired-do-kill-lines
        :desc "dirvish-move" "m" #'dirvish-move
        :desc "dirvish-narrow" "n" #'dirvish-narrow
        :desc "delete-pair" "p" #'delete-pair)
       (:prefix ("e" . "elfeed")
        :desc "elfeed" "e" #'elfeed
        :desc "elfeed update" "u" #'elfeed-update)
       (:prefix ("f" . "fzf")
        :desc "Starts fzf session in dir" "f" #'fzf-directory
        :desc "consult-git-grep" "g" #'consult-git-grep
        :desc "consult-ripgrep" "r" #'consult-ripgrep)
       (:prefix ("o" . "org")
        :desc "agenda exit (kill its buffers)" "q" #'org-agenda-exit
        :desc "revert all org buffers" "r" #'org-revert-all-org-buffers)
       (:prefix ("t" . "t bindings")
        :desc "org-babel-tangle" "t" #'org-babel-tangle)))

(map! :leader
      (:prefix "t"
       :desc "Toggle line highlight in buffer" "h" #'hl-line-mode
       :desc "Toggle line highlight globally" "H" #'global-hl-line-mode
       :desc "Toggle markdown-view-mode"      "M" #'ax/toggle-markdown-mode
       :desc "Toggle truncate lines"          "T" #'toggle-truncate-lines
       :desc "Toggle treemacs"                "t" #'+treemacs/toggle))

(after! magit
  (setq magit-section-initial-visibility-alist
        '((unpulled . show)
          (unpushed . show))))

(custom-set-faces
 '(markdown-header-face ((t (:inherit (font-lock-function-name-face variable-pitch) :weight bold))))
 '(markdown-header-face-1 ((t (:inherit markdown-header-face :height 1.6))))
 '(markdown-header-face-2 ((t (:inherit markdown-header-face :height 1.5))))
 '(markdown-header-face-3 ((t (:inherit markdown-header-face :height 1.4))))
 '(markdown-header-face-4 ((t (:inherit markdown-header-face :height 1.3))))
 '(markdown-header-face-5 ((t (:inherit markdown-header-face :height 1.2))))
 '(markdown-header-face-6 ((t (:inherit markdown-header-face :height 1.1)))))

(defun ax/toggle-markdown-mode ()
  "Toggle between `markdown-mode` and `markdown-view-mode`."
  (interactive)
  (if (eq major-mode 'markdown-view-mode)
      (markdown-mode)
    (markdown-view-mode)))

(when-let* ((gdiff (executable-find "gdiff")))
  (setq diff-command gdiff))

(when-let* ((gls (executable-find "gls")))
  (setq insert-directory-program gls))

(setq org-directory "~/org/")

(after! org
  (setq org-agenda-files (list org-directory)))

(after! org-agenda
  (add-to-list 'org-agenda-custom-commands
               '("A" "All TODO entries in ~/org (ax)" alltodo ""
                 ((org-agenda-files
                   (directory-files-recursively
                    org-directory org-agenda-file-regexp nil
                    (lambda (dir) (not (string-prefix-p "." (file-name-nondirectory dir))))))))))

(dolist (spec '((org-level-1 :height 1.25) (org-level-2 :height 1.20)
                (org-level-3 :height 1.15) (org-level-4 :height 1.10)
                (org-level-5 :height 1.05) (org-document-title :height 1.5)
                (org-agenda-done :weight normal)))
  (face-spec-set (car spec) `((t ,@(cdr spec))) 'face-override-spec))

(after! org
  (add-to-list 'org-modules 'org-habit t)
  (setq org-habit-show-all-today t))

(setq org-log-into-drawer t)

(defvar ax/org-todo-file "~/org/todo.org")

(defun ax/org-collapse-except-dashed ()
  "Collapse all; show child headings of level-1 headings starting with \"-- \"."
  (interactive)
  (org-cycle-overview)
  (save-excursion
    (goto-char (point-min))
    (while (re-search-forward "^\\* -- " nil t)
      (when (org-at-heading-p)
        (org-fold-show-children)))))

(defun ax/org-maybe-collapse-except-dashed ()
  "Apply `ax/org-collapse-except-dashed' when visiting `ax/org-todo-file'."
  (when (and buffer-file-name
             (file-equal-p buffer-file-name ax/org-todo-file))
    (ax/org-collapse-except-dashed)))

(add-hook 'find-file-hook #'ax/org-maybe-collapse-except-dashed)

(setq ispell-program-name "hunspell")

(setq ispell-dictionary "en-GB,de-DE")
(setq ispell-local-dictionary "en-GB,de-DE")
(setq ispell-hunspell-dictionary-alist
      '(("en-GB,de-DE" "[[:alpha:]]" "[^[:alpha:]]" "'" nil ("-d" "en-GB,de-DE") nil utf-8)))

(when (file-exists-p "/home/ax/x/ax.el") (load-file "/home/ax/x/ax.el"))
