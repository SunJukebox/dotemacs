;;; yasnippet-config.el --- Provides and configure yasnippet -*- lexical-binding: t -*-
;;; Commentary:
;;
;; This provides the yasnippet package, which allows me to auto-generate a certain control flow.
;; It can be a loop, a conditional, whatever.  It allows me to quickly and easily insert snippets of text
;; Snippets are expanded by typing enough of it in, and them pressing "<tab>" to enter it.
;; It is important to note that this IS NOT the little dropdown that I get while typing.
;; That's provided by company.  Snippets are predefined in their respective file(s).
;;
;;; Code:

(use-package yasnippet
  :hook (((LaTeX-mode org-mode) . yas-minor-mode))
  ;; :bind (:map yas-minor-mode-map
  ;;        ;; If there was a menu for selecting snippets, provide an escape route
  ;;        ("<escape>" . #'yas-exit-snippet))
  :config
  (yas-reload-all)
  (yas-global-mode 1)
  (defvar yas-snippet-dirs
    (list (concat user-emacs-directory "snippets") yasnippet-snippets-dir)
    "List of directories to find snippets for the yasnippet package.")
  :custom
  (tab-always-indent 'complete) ;; Tabs indent
  (yas-prompt-functions
   '(yas-completing-prompt ;; List of prompts that yasnippet can go through
     yas-ido-prompt
     yas-dropdown-prompt)))

(use-package yasnippet
  :defer
  :config
  (use-package cdlatex
    :hook ((cdlatex-tab . yas-expand)
           (cdlatex-tab . cdlatex-in-yas-field))
    :bind (:map yas-keymap
                ("TAB" . yas-next-field-or-cdlatex)
                ([tab] . yas-next-field-or-cdlatex))
    :config
    ;; Allow cdlatex tab to work inside Yas fields
    (defun cdlatex-in-yas-field ()
      ;; Check if we're at the end of the Yas field
      (when-let* ((_ (overlayp yas--active-field-overlay))
                  (end (overlay-end yas--active-field-overlay)))
        (if (>= (point) end)
            ;; Call yas-next-field if cdlatex can't expand here
            (let ((s (thing-at-point 'sexp)))
              (unless (and s (assoc (substring-no-properties s)
                                    cdlatex-command-alist-comb))
                (yas-next-field-or-maybe-expand)
                t))
          ;; otherwise expand and jump to the correct location
          (let (cdlatex-tab-hook minp)
            (setq minp
                  (min (save-excursion (cdlatex-tab)
                                       (point))
                       (overlay-end yas--active-field-overlay)))
            (goto-char minp) t))))

    ;; (add-hook 'cdlatex-tab-hook #'yas-expand)
    ;; (add-hook 'cdlatex-tab-hook #'cdlatex-in-yas-field)
    ;; (define-key yas-keymap (kbd "TAB")
    ;; (define-key yas-keymap [tab] 'yas-next-field-or-cdlatex)
    (defun yas-next-field-or-cdlatex nil
      (interactive)
      "Jump to the next Yas field correctly with cdlatex active."
      (if
          (or (bound-and-true-p cdlatex-mode)
              (bound-and-true-p org-cdlatex-mode))
          (cdlatex-tab)
        (yas-next-field-or-maybe-expand)))))

;;; yasnippet-snippets provides a large amount of snippets for yasnippet to work with.
;;; There are an innumerable amount of snippets for many, many languages.
;;; This provides a good starting set of yasnippet snippets to use for most major modes.

;; (use-package yasnippet-snippets
;;   :after (yasnippet)
;;   :ensure t
;;   :config (yasnippet-snippets-initialize))

;; Automatic snippet
(use-package aas
  :hook ((LaTeX-mode . aas-activate-for-major-mode)
         (org-mode . aas-activate-for-major-mode)))
;; (use-package aas
;;   :hook ((LaTeX-mode . aas-activate-for-major-mode)
;;          (org-mode . aas-activate-for-major-mode))
;;   :config
;;   (aas-set-snippets 'text-mode
;;                     ;; expand unconditionally
;;                     "mk" (lambda () (interactive)
;;                            (yas-expand-snippet "\\\\($1\\\\)$0"))
;;                     "dm" (lambda () (interactive)
;;                            (yas-expand-snippet "\\\\[\n\t$1\n\\\\]$0"))
;;                     ;; (yas-expand-snippet "\\begin{equation*}\n  $0\n\\end{equation*}"))
;;                     ;; alternative snippet:
;;                     ;; "alig" (lambda () (interactive)
;;                     ;;   (yas-expand-snippet "\\begin{align*}\n  $0\n\\end{align*}"))
;;                     ;; "eqn" (lambda () (interactive)
;;                     ;;   (yas-expand-snippet "\\begin{equation}\n  $0\n\\end{equation}"))
;;                     ;; "cite" (lambda () (interactive)
;;                     ;;   (yas-expand-snippet "\\cite{$0}"))
;;                     ;; "cref" (lambda () (interactive)
;;                     ;;   (yas-expand-snippet "\\Cref{$0}"))
;;                     ;; "eqref" (lambda () (interactive)
;;                     ;;   (yas-expand-snippet "~\\eqref{$0}"))
;;                     ;; "latex"  "\\LaTeX"
;;                     "TEMPLATE" (lambda () (interactive)
;;                                  (yas-expand-snippet "\\documentclass[12pt,a4paper]{article}\n\n\\usepackage{~/.local/share/tex/onghaik}\n\n\begin{document}\n\n$0\n\n\\end{document}"))))

(use-package laas
  :hook ((LaTeX-mode . laas-mode)
         (org-mode . laas-mode))
  :config
  (aas-set-snippets 'laas-mode
    :cond #'texmathp ; expand only while in math. You can add some snippets here.
    "+dint" (lambda () (interactive)
              (yas-expand-snippet "\\int_{$1}^{$2} $0"))
    :cond (lambda () (not (texmathp))) ; expand only outside of math mode
    "mk" (lambda () (interactive)
           (yas-expand-snippet "\\\\($1\\\\)$0"))
    "dm" (lambda () (interactive)
           (yas-expand-snippet "\\\\[\n\t$1\n\\\\]$0"))))

(provide 'yasnippet-config)
;;; yasnippet-config.el ends here
