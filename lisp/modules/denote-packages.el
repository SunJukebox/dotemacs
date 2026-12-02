;;; denote-packages.el --- Denote packages           -*- lexical-binding: t; -*-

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

(add-to-list 'package-selected-packages 'denote)
(add-to-list 'package-selected-packages 'denote-journal)
(add-to-list 'package-selected-packages 'denote-markdown)
(add-to-list 'package-selected-packages 'denote-sequence)
(add-to-list 'package-selected-packages 'denote-silo)

(provide 'denote-packages)
;;; denote-packages.el ends here
