;;; tex-config.el --- Provides and changes how I want to work with TeX-based docs -*- lexical-binding: t -*-
;;; Commentary:
;;
;; Auctex provides many QoL things for editing TeX/LaTeX documents
;; However, it also defaults to the BibTeX citation database. BibTeX
;; is fairly old, so I prefer to use BibLaTeX instead. To go along
;; with BibLaTeX, I use Biber as the backend citation and
;; cross-referencing manager.
;;
;; https://karthinks.com/software/latex-input-for-impatient-scholars/#
;; https://speckhofer.github.io/posts/latex-auto-activating-snippets-in-emacs/
;;
;;; Code:


(require 'tex)

;; (use-package auctex
;;   :init
;;   ;; Force auctex (the strictly superior (La)TeX major-mode) to be used by setting
;;   ;; both the auto-mode-alist and remapping the built-in latex-mode and tex-mode
;;   ;; major modes to the auctex versions.
;;   (add-to-list 'auto-mode-alist '("\\.tex\\'" . LaTeX-mode))
;;   (add-to-list 'major-mode-remap-alist '(latex-mode . LaTeX-mode))
;;   (add-to-list 'major-mode-remap-alist '(tex-mode . TeX-mode))
;;   :hook
;;   (;;(LaTeX-mode . turn-on-auto-fill)
;;    (LaTeX-mode . LaTeX-math-mode))
;;   :custom
;;   (TeX-parse-self t) ;; Parse multifile documents automagically
;;   (TeX-auto-save t) ;; Enables parsing upon saving the document
;;   (TeX-show-compilation nil) ;; Always show compilation output
;;   (TeX-global-PDF-mode t) ;; Make the default TeX mode PDF mode
;;   (TeX-command-default "pdflatex") ;; Default compile to PDF
;;   ;; (LaTeX-biblatex-use-Biber t) ;; Make biblatex use Biber automatically
;;   (TeX-electric-sub-and-superscript t) ;; Inserts {} automaticly on _ and ^
;;   (TeX-source-correlate-mode t) ;; Correlate output to input so we can easily navigate
;;   (TeX-source-correlate-method 'synctex)
;;   (TeX-source-correlate-start-server t)
;;   ;; Tectonic
;;   (TeX-engine-alist '((default
;;                           "Tectonic"
;;                           "tectonic -X compile -f plain %T"
;;                           "tectonic -X watch"
;;                           nil)))
;;   (LaTeX-command-style '(("" "%(latex)")))
;;   (TeX-process-asynchronous t)
;;   (TeX-check-TeX nil)
;;   (TeX-engine 'default))

(use-package auctex
  :init
  ;; use AUCTeX for all TeX files
  (add-to-list 'auto-mode-alist '("\\.tex\\'" . LaTeX-mode))
  (add-to-list 'major-mode-remap-alist '(latex-mode . LaTeX-mode))
  (add-to-list 'major-mode-remap-alist '(tex-mode . TeX-mode))

  :hook
  (LaTeX-mode . LaTeX-math-mode)

  :custom
  ;; AUCTeX
  (TeX-parse-self t)
  (TeX-auto-save t)
  (TeX-show-compilation nil)
  (TeX-global-PDF-mode t)
  (TeX-command-default "LaTeX")
  (TeX-electric-sub-and-superscript t)

  ;; SyncTeX
  (TeX-source-correlate-mode t)
  (TeX-source-correlate-method 'synctex)
  (TeX-source-correlate-start-server t)

  ;; Tectonic
  (TeX-engine-alist '((default
                       "Tectonic"
                       "tectonic -X compile -f plain %T"
                       "tectonic -X compile -f latex -Z search-path=$HOME/texmf/tex/latex -Z search-path=$HOME/texmf/bibtex/bst %T"
                       nil)))
  (LaTeX-command-style '(("" "%(latex)")))
  (TeX-process-asynchronous t)
  (TeX-check-TeX nil)
  (TeX-engine 'default)

  :config
  (add-to-list 'TeX-command-list
	       '("Tectonic"
		 "%(latex)"
		 TeX-run-TeX
		 nil
		 t
		 :help "Compile with Tectonic")))

;; CDLatex settings
(use-package cdlatex
  ;; :ensure t
  :after latex
  :hook (LaTeX-mode . turn-on-cdlatex)
  :bind (:map cdlatex-mode-map
              ("<tab>" . cdlatex-tab))
  :custom
  (cdlatex-math-symbol-prefix ?\;)
  (cdlatex-math-modify-prefix ?\#)
  (cdlatex-sub-super-scripts-outside-math-mode nil))


;; Make cdlatex play nice inside org tables
(use-package lazytab
  :load-path "plugins/"
  :bind (:map orgtbl-mode-map
              ("<tab>" . lazytab-org-table-next-field-maybe)
              ("TAB" . lazytab-org-table-next-field-maybe))
  :after cdlatex
  :demand t
  :config
  (add-hook 'cdlatex-tab-hook #'lazytab-cdlatex-or-orgtbl-next-field 90)
  (dolist (cmd '(("smat" "Insert smallmatrix env"
                  "\\left( \\begin{smallmatrix} ? \\end{smallmatrix} \\right)"
                  lazytab-position-cursor-and-edit
                  nil nil t)
                 ("bmat" "Insert bmatrix env"
                  "\\begin{bmatrix} ? \\end{bmatrix}"
                  lazytab-position-cursor-and-edit
                  nil nil t)
                 ("pmat" "Insert pmatrix env"
                  "\\begin{pmatrix} ? \\end{pmatrix}"
                  lazytab-position-cursor-and-edit
                  nil nil t)
                 ("tbl" "Insert table"
                  "\\begin{table}\n\\centering ? \\caption{}\n\\end{table}\n"
                  lazytab-position-cursor-and-edit
                  nil t nil)))
    (push cmd cdlatex-command-alist))
  (cdlatex-reset-mode))

(provide 'tex-config)
;;; tex-config.el ends here
