;; guix.scm --- My Emacs configuration

(use-modules (guix build-system copy)
             (guix gexp)
             (guix git)
             (guix git-download)
             ((guix licenses)
              #:prefix license:)
             (guix packages)
             (guix profiles)
             (guix utils)
             (srfi srfi-13)

             (gnu)
             (gnu packages)
             (gnu services))

(use-package-modules emacs emacs-xyz imagemagick python-xyz tree-sitter)

(define vcs-file?
  ;; Return true if the given file is under version control.
  (or (git-predicate (current-source-directory))
      (const #t)))

(define my-emacs-init.el
  (local-file "init.el"))

;;; Dependencies.
(define %tree-sitter-langs
  (list tree-sitter-c tree-sitter-cpp tree-sitter-elisp tree-sitter-python))

(define %lang-servers
  (list python-lsp-server))

(define %emacs-packages
  (append (list
           ;; Emacs.
           (if (getenv "WAYLAND_DISPLAY") emacs-pgtk emacs)

           ;; Configuration.
           ;; emacs-no-littering
           
           ;; Base
           emacs-avy
           emacs-embark
           emacs-vertico
           emacs-marginalia
           emacs-cape
           emacs-corfu
           emacs-consult
           emacs-kind-icon
           emacs-eat
           emacs-orderless
           emacs-meow

           ;; Dev
           ;; Git.
           emacs-magit
           emacs-magit-todos
           emacs-forge
           emacs-git-modes

           ;; Markdown
           emacs-markdown-mode

           ;; TeX
           emacs-auctex
           emacs-cdlatex
           emacs-aas
	   
           ;; Lisps and Schemes
           emacs-flycheck
           emacs-flycheck-guile
           emacs-geiser
           emacs-geiser-guile
           emacs-guix
           emacs-macrostep
           emacs-macrostep-geiser
           ;; emacs-parinfer-rust-mode
           emacs-paredit

           ;; Snippets.
           emacs-yasnippet

           ;; Org-mode
           emacs-org-roam

	   ;; Note-taking
	   emacs-denote
	   emacs-denote-journal
	   emacs-denote-markdown
	   emacs-denote-sequence
	   emacs-denote-silo

           ;; Doc-toc
           emacs-pdf-tools
           emacs-djvu
           emacs-doc-toc

	   ;; Dependencies
	   imagemagick) %tree-sitter-langs %lang-servers))

;;; Profile.
;;;
;;; Use actual package objects rather than package
;;; specifications.

(define my-emacs-profile
  (profile (name "my-emacs-profile")
           (content (packages->manifest %emacs-packages))))

;;; Launcher.
;;;
;;; Use the current working directory as the Emacs
;;; initialization directory.

(define my-emacs-script
  (program-file "my-emacs"
                (with-imported-modules '((guix build utils))
                                       #~(begin
                                           (use-modules (srfi srfi-26)
                                                        (guix build utils))

                                           (define (getenv/non-empty name)
                                             (and=> (getenv name)
                                                    (lambda (s)
                                                      (and (not (string-null? s))
                                                           s))))

                                           (define %xdg-data-home
                                             (or (getenv/non-empty "XDG_DATA_HOME")
                                                 (and=> (getenv/non-empty "HOME")
                                                        (cut in-vicinity <> ".local/share"))
                                                 (error "neither XDG_DATA_HOME nor HOME is set in the environment")))

                                           (define %init-dir
                                             (in-vicinity %xdg-data-home "my-emacs"))
                                           (define %init.el
                                             (in-vicinity %init-dir "init.el"))

                                           (unless (file-exists? %init-dir)
                                             (mkdir-p %init-dir))

                                           (when (file-exists? %init.el)
                                             (unless (and (eq? (stat:type (lstat %init.el)) 'symlink)
                                                          (string=? (readlink %init.el) #+my-emacs-init.el))
                                               (delete-file %init.el)))

                                           (unless (file-exists? %init.el)
                                             (symlink #+my-emacs-init.el %init.el))

                                           (apply invoke
                                                  "guix" "shell" "-p" #$my-emacs-profile
                                                  "--"
                                                  "emacs" "-mm" "--init-directory" %init-dir
                                                  (cdr (command-line)))))))

;;; Package.
;;;
;;; copy-build-system installs the four configuration
;;; components, then installs the launcher.

(define my-emacs-package
  (package
    (name "my-emacs")
    (version "0.0.0")
    (source
     (local-file "."
                 "my-emacs-checkout"
                 #:recursive? #t
                 #:select? vcs-file?))
    (build-system copy-build-system)
    (arguments
     (list
      #:install-plan
      #~'(("early-init.el" "early-init.el")
          ("init.el" "init.el")
          ("lisp/" "lisp/")
          ("plugins/" "plugins/"))
      #:phases
      #~(modify-phases %standard-phases
          (add-after 'install 'install-launcher
            (lambda* (#:key outputs #:allow-other-keys)
              (use-modules (guix build utils))
              (let ((dest (in-vicinity #$output "bin/my-emacs")))
                (mkdir-p (dirname dest))
                (copy-file #$my-emacs-script dest)
                (make-desktop-entry-file (in-vicinity #$output
                                          "share/applications/my-emacs-dev.desktop")
                 #:name "My Emacs Config (Dev)"
                 #:generic-name
                 "Starter Emacs configuration to work with Guix"
                 #:comment "Edit text"
                 #:mime-type '("text/english" "text/plain"
                               "text/x-makefile"
                               "text/x-c++hdr"
                               "text/x-c++src"
                               "text/x-chdr"
                               "text/x-csrc"
                               "text/x-java"
                               "text/x-moc"
                               "text/x-pascal"
                               "text/x-tcl"
                               "text/x-tex"
                               "application/x-shellscript"
                               "text/x-c"
                               "text/x-c++")
                 #:exec dest
                 #:icon "emacs"
                 #:categories '("Development" "TextEditor")
                 #:startup-w-m-class "Emacs")))))))
    (home-page "")
    (synopsis "My custom Emacs configuration")
    (description "A personal GNU Emacs configuration with
declaratively managed packages, tree-sitter grammars,
language servers, and a development launcher.")
    (license license:gpl3+)))

;;; Return the package for Guix.
my-emacs-package
