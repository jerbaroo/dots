;;; $DOOMDIR/packages.el -*- lexical-binding: t; no-byte-compile: t -*-

(package! clipetty)
(package! evil-snipe :disable t)
(package! persp-mode-tab-bar
  :recipe (:host github :repo "Jotham-LEC/persp-mode-tab-bar")
  :pin "9b3ea4b8d3e35de402991a3a7f4171bf17e1ba6a")
(package! zoom)
