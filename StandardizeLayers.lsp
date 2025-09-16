(defun c:StandardizeLayers (/ targetLayer lyr hiddenSet ;defaultSet 
                              pointSet txtSet itemNoteSet ent i)

  ;; Start a single undo group for the entire operation
  (command "_.UNDO" "_Begin")

  ;; Thaw all layers
  (princ "\nThawing all layers...")
  (command "_.-LAYER" "_Thaw" "*" "")

  ;; Turn on all layers
  (princ "\nTurning on all layers...")
  (command "_.-LAYER" "_ON" "*" "")

  ;; Unlock NOTES, HiddenObjects, and Default layers
  (princ "\nUnlocking NOTES, HiddenObjects, and Default layers...")
  (command "_.-LAYER" "_Unlock" "NOTES,HiddenObjects,Default" "")

  ;; Thaw NOTES, HiddenObjects, and Default layers
  (command "_.-LAYER" "_Thaw" "NOTES,HiddenObjects,Default" "")

  ;; Set properties of all objects to ByLayer
  (princ "\nSetting object properties to ByLayer...")
  (command "_.-SETBYLAYER" "_ALL" "" "_Yes" "_Yes")

  ;; Define the target layer for text entities
  (setq targetLayer "TEXT")

  ;; Check if the target layer exists, and create it if not
  (if (not (tblsearch "LAYER" targetLayer))
    (progn
      (princ (strcat "\nLayer \"" targetLayer "\" not found. Creating it."))
      (command "_.-LAYER" "_Make" targetLayer "")
    )
  )

  ;; Select all TEXT and MTEXT entities in the drawing
  (setq lyr (ssget "_X" '((0 . "TEXT,MTEXT"))))

  ;; If text entities are found, change their layer
  (if lyr
    (progn
      (princ (strcat "\nMoving " (itoa (sslength lyr)) " text entities to layer \"" targetLayer "\"."))
      (command "_.CHPROP" lyr "" "_LA" targetLayer "")
    )
    (princ "\nNo text entities found.")
  )

  ;; 🔥 Erase all objects on HiddenObjects layer
  (setq hiddenSet (ssget "_X" '((8 . "HiddenObjects"))))
  (if hiddenSet
    (progn
      (princ (strcat "\nErasing " (itoa (sslength hiddenSet)) " objects from layer HiddenObjects."))
      (command "_.ERASE" hiddenSet "")
    )
    (princ "\nNo objects found on layer HiddenObjects.")
  )

  ;; ;; 🔥 Erase all objects on Default layer (COMMENTED OUT by request)
  ;; (setq defaultSet (ssget "_X" '((8 . "Default"))))
  ;; (if defaultSet
  ;;   (progn
  ;;     (princ (strcat "\nErasing " (itoa (sslength defaultSet)) " objects from layer Default."))
  ;;     (command "_.ERASE" defaultSet "")
  ;;   )
  ;;   (princ "\nNo objects found on layer Default.")
  ;; )

  ;; 🔥 Erase all POINT entities
  (setq pointSet (ssget "_X" '((0 . "POINT"))))
  (if pointSet
    (progn
      (princ (strcat "\nErasing " (itoa (sslength pointSet)) " POINT entities."))
      (command "_.ERASE" pointSet "")
    )
    (princ "\nNo POINT entities found.")
  )

  ;; 🔥 Erase all TEXT entities with height < 0.07
  (setq txtSet (ssget "_X" '((0 . "TEXT"))))
  (if txtSet
    (progn
      (princ "\nChecking TEXT entities for height < 0.07...")
      (setq i 0)
      (while (< i (sslength txtSet))
        (setq ent (ssname txtSet i))
        (if (< (cdr (assoc 40 (entget ent))) 0.07)
          (command "_.ERASE" ent "")
        )
        (setq i (1+ i))
      )
    )
    (princ "\nNo TEXT entities found.")
  )

  ;; 🔥 Erase all block references with name = "ITEM NOTE & LABEL"
  (setq itemNoteSet (ssget "_X" '((0 . "INSERT") (2 . "ITEM NOTE & LABEL"))))
  (if itemNoteSet
    (progn
      (princ (strcat "\nErasing " (itoa (sslength itemNoteSet)) " block references of ITEM NOTE & LABEL."))
      (command "_.ERASE" itemNoteSet "")
    )
    (princ "\nNo ITEM NOTE & LABEL blocks found.")
  )
  
      ;; 🔥 Erase all block references with name = "NOTES"
  (setq itemNoteSets (ssget "_X" '((0 . "INSERT") (2 . "NOTES"))))
  (if itemNoteSets
    (progn
      (princ (strcat "\nErasing " (itoa (sslength itemNoteSets)) " block references of NOTES."))
      (command "_.ERASE" itemNoteSets "")
    )
    (princ "\nNo NOTES blocks found.")
  )
 
  ;; End the undo group
  (command "_.UNDO" "_End")

  ;; ⚡ Purge unused items
  (princ "\nPurging unused layers, blocks, linetypes...")
  (command "_.-PURGE" "_ALL" "*" "_N")

  ;; ⚡ Zoom extents
  (princ "\nZooming to extents...")
  (command "_.ZOOM" "_E")

  (princ "\nStandardization complete.")
  (princ) ; Suppress return value
)
