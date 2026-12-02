;;; denote-config.el --- Denote config               -*- lexical-binding: t; -*-

;; Copyright (C) 2026  Kyle

;; Author: Kyle <kyle@portandum>
;; Keywords: 

;; This program is free software; you can redistribute it and/or modify
;; it under the terms of the GNU General Public License as published by
;; the Free Software Foundation, either version 3 of the License, or
;; (at your option) any later version.

;; This program is distributed in the hope that it will be useful,
;; but WITHOUT ANY WARRANTY; without even the implied warranty of
;; MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
;; GNU General Public License for more details.

;; You should have received a copy of the GNU General Public License
;; along with this program.  If not, see <https://www.gnu.org/licenses/>.

;;; Commentary:

;; 

;;; Code:

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;
;;;   Note Taking: Denote
;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;; Denote is a simple but powerful note-taking system that relies on a
;; file-naming schema to make searching and finding notes easily. The
;; Denote package provides commands that make the note taking scheme
;; easy to follow. See the manual at:
;;
;;     https://protesilaos.com/emacs/denote
;;
;; The denote package itself provides the core of the file
;; naming/tagging scheme. There are a handful of extra packages that
;; provide additional utilities:
;;
;;  - denote-journal: create daily notes
;;
;;  - denote-sequence: create "folgezettle", i.e. hierarchy/sequences
;;    of related notes
;;
;;  - denote-markdown: utilities to make denote work smoother with
;;    markdown-type files
;;
;;  - denote-silo: create separate "silos" of notes that live in
;;    different directories
;;
;; Each package is thoughtfully crafted and exceptionally
;; well-documented, as is typical with any package written by
;; Protesilaos "Prot" Stavrou.

(use-package denote
  :custom
  ;; Default file type. Accepts 'text 'markdown-yaml 'markdown-toml
  (denote-file-type 'org)
  :config
  (denote-rename-buffer-mode)

  ;; (setq denote-templates
	;; '((math ."\n#+LATEX_HEADER: \\usepackage{my-note}\n\n")))

  (with-eval-after-load 'org-capture
    (add-to-list 'org-capture-templates
		 '("d" "Default denote note" plain
                   (file denote-last-path)
                   #'denote-org-capture
                   :no-save t
                   :immediate-finish nil
                   :kill-buffer t
                   :jump-to-captured t))
    (add-to-list 'org-capture-templates
		 '("D" "Default denote note with prompts" plain
		   (file denote-last-path)
		   (function
		    (lambda ()
		      (denote-org-capture-with-prompts :title :keywords :subdirectory)))
		   :no-save t
		   :immediate-finish nil
		   :kill-buffer t
		   :jump-to-captured t))
    (add-to-list 'org-capture-templates
               '("m" "Math note" plain
                 (file denote-last-path)
                 (function
                  (lambda ()
                    (let ((denote-use-directory (expand-file-name "math" (denote-directory)))
                          (denote-use-template 'math))
                      (denote-org-capture-with-prompts :title :keywords))))
                 :no-save t
                 :immediate-finish nil
                 :kill-buffer t
                 :jump-to-captured t))))

(use-package denote-journal
  :after denote
  :custom
  ;; Other good variables to configure: denote-journal-directory, denote-journal-title-format
  (denote-journal-keyword "journal"))

(use-package denote-markdown
  :after denote)

(use-package denote-sequence
  :after denote)

(use-package denote-silo
  :after denote)

(provide 'denote-config)
;;; denote-config.el ends here
