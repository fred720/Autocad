;; Defines a command "SETLAYERS" to configure layer properties safely.
(defun c:SetLayers ()
  ;; Suppress command-line chatter for cleaner execution
  (setvar "CMDECHO" 0)

  (princ "\nProcessing layer colors...")

  ;; Check for layer "1" and set its color if it exists
  (if (tblsearch "LAYER" "1")
    (command "-layer" "color" "white" "1" "")
    (princ "\nLayer '1' not found, skipping.")
  )

  ;; Check for layer "2" and set its color if it exists
  (if (tblsearch "LAYER" "2")
    (command "-layer" "color" "green" "2" "")
    (princ "\nLayer '2' not found, skipping.")
  )

  ;; Check for layer "3" and set its color if it exists
  (if (tblsearch "LAYER" "3")
    (command "-layer" "color" "yellow" "3" "")
    (princ "\nLayer '3' not found, skipping.")
  )
  
  ;; Restore the command-line echo setting
  (setvar "CMDECHO" 1)

  ;; Notify user of completion
  (princ "\nLayer color processing complete.")
  
  ;; Exit the function quietly
  (princ)
)

;; Notify user that the file has been loaded and provide the command to run
(princ "\n'SetLayers.lsp' loaded. Type SETLAYERS to run.")
(princ)

