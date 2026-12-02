;;; dired-config.el --- Configure dired -*- lexical-binding: t -*-
;;; Commentary:
;;; Code:

;; C-x C-j is bound to the (dired-jump) command by default. Put on the more
;; obvious C-x d.
;; We leave the more powerful, but verbose, (dired) command on C-x D
;; It is safe to use keymap-global-set here because these dired commands are set
;; in the global-map.
(use-package dired
  :ensure nil ; built-in
  :commands (dired dired-jump)
  :bind (("C-x d" . dired-jump)
         ("C-x D" . dired))
  :init
  (keymap-global-unset "C-x C-j")
  ;; :custom
  ;; (dired-recursive-copies #'always)
  ;; (dired-recursive-deletes #'always)
  ;; (delete-by-moving-to-trace t)
  ;; (dired-dwim-target t)
  :config
  (setq dired-free-space nil
        dired-deletion-confirmer 'y-or-n-p
        dired-filter-verbose nil
        dired-recursive-deletes 'top
        dired-recursive-copies 'always
        dired-vc-rename-file t
        dired-create-destination-dirs 'ask
        ;; Suppress Dired buffer kill prompt for deleted dirs
        dired-clean-confirm-killing-deleted-buffers nil

        auto-revert-remote-files nil

        ;; Auto refresh Dired buffers, but only if the directory's modification
        ;; time has changed on disk. Using `dired-directory-changed-p' is
        ;; efficient: it avoids the unconditional re-renders of `t', and skips the
        ;; heavy overhead of `dired-buffer-stale-p' (which makes blocking I/O
        ;; calls for every inserted subdirectory, causing UI freezes on
        ;; remote/network drives).
        dired-auto-revert-buffer 'dired-directory-changed-p)

  ;; Automatically revert destination Dired buffers after file operations
  ;; (e.g., copying or renaming), but skip remote directories to prevent
  ;; TRAMP network latency and UI freezes.
  (defun onghaik/local-dir-p (dir)
    "Return non-nil if DIR is a local directory."
    (not (file-remote-p dir)))

  (setq dired-do-revert-buffer #'onghaik/local-dir-p

        ;; dired-omit-mode
        dired-omit-verbose nil
        dired-omit-files "\\`[.]\\'"

        ls-lisp-verbosity nil
        ls-lisp-dirs-first t))

(provide 'dired-config)
;;; dired-config.el ends here
