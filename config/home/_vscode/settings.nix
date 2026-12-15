# Requires the "VSCode Vim" extension (vscodevim.vim).
# Theme and font keys live in ../vscode.nix (Stylix's VS Code target is off).
{
  "editor.lineNumbers" = "relative";

  "editor.wordWrap" = "off";

  "editor.tabSize" = 2;
  "editor.insertSpaces" = true;
  "editor.detectIndentation" = false;

  "editor.renderLineHighlight" = "all";

  "editor.rulers" = [ 81 ];

  "editor.renderWhitespace" = "boundary";

  "editor.glyphMargin" = true;

  "editor.formatOnSave" = true;

  "editor.quickSuggestionsDelay" = 250;

  "editor.suggest.maxVisibleSuggestions" = 10;

  "editor.folding" = true;
  "editor.showFoldingControls" = "always";
  "editor.foldingImportsByDefault" = false;

  "editor.autoIndent" = "full";

  "editor.guides.indentation" = true;
  "editor.guides.highlightActiveIndentation" = true;
  "editor.bracketPairColorization.enabled" = true;

  "editor.inlayHints.enabled" = "off";

  "editor.minimap.enabled" = false;

  "workbench.editor.openSideBySideDirection" = "right";

  "files.trimTrailingWhitespace" = true;
  "files.insertFinalNewline" = true;

  "editor.find.smartCase" = true;
  "search.smartCase" = true;

  "workbench.startupEditor" = "none";

  "window.zoomLevel" = 1;

  "terminal.integrated.cursorStyle" = "line";

  "vim.leader" = " ";

  "vim.hlsearch" = true;

  "vim.incsearch" = true;

  "vim.ignorecase" = true;

  "vim.smartcase" = true;

  "vim.useSystemClipboard" = true;

  # needed for <C-*> bindings below
  "vim.useCtrlKeys" = true;

  "vim.timeout" = 300;

  "vim.commentary" = true;

  "vim.surround" = true;

  "vim.camelCaseMotion.enable" = true;

  "vim.highlightedyank.enable" = true;
  "vim.highlightedyank.duration" = 200;

  "vim.foldfix" = true;

  "vim.easymotion" = true;

  "vim.normalModeKeyBindingsNonRecursive" = [
    {
      before = [ "<Esc>" ];
      commands = [ ":nohl" ];
    }

    {
      before = [
        "["
        "p"
      ];
      after = [ "P" ];
    }
    {
      before = [
        "]"
        "p"
      ];
      after = [ "p" ];
    }

    {
      before = [ "<C-h>" ];
      commands = [ "workbench.action.focusLeftGroup" ];
    }
    {
      before = [ "<C-j>" ];
      commands = [ "workbench.action.focusBelowGroup" ];
    }
    {
      before = [ "<C-k>" ];
      commands = [ "workbench.action.focusAboveGroup" ];
    }
    {
      before = [ "<C-l>" ];
      commands = [ "workbench.action.focusRightGroup" ];
    }

    {
      before = [ "<C-s>" ];
      commands = [ ":w" ];
    }

    {
      before = [
        "\\"
        "w"
      ];
      commands = [ "editor.action.toggleWordWrap" ];
    }

    {
      before = [
        "\\"
        "h"
      ];
      after = [
        ":"
        "s"
        "e"
        "t"
        " "
        "h"
        "l"
        "s"
        "e"
        "a"
        "r"
        "c"
        "h"
        "!"
        "<Enter>"
      ];
    }

    {
      before = [
        "]"
        "b"
      ];
      commands = [ "workbench.action.nextEditor" ];
    }
    {
      before = [
        "["
        "b"
      ];
      commands = [ "workbench.action.previousEditor" ];
    }

    {
      before = [
        "]"
        "d"
      ];
      commands = [ "editor.action.marker.next" ];
    }
    {
      before = [
        "["
        "d"
      ];
      commands = [ "editor.action.marker.prev" ];
    }
    {
      before = [
        "]"
        "e"
      ];
      commands = [ "editor.action.marker.nextInFiles" ];
    }
    {
      before = [
        "["
        "e"
      ];
      commands = [ "editor.action.marker.prevInFiles" ];
    }

    {
      before = [
        "]"
        "q"
      ];
      commands = [ "workbench.action.editor.nextChange" ];
    }
    {
      before = [
        "["
        "q"
      ];
      commands = [ "workbench.action.editor.previousChange" ];
    }
    {
      before = [
        "]"
        "Q"
      ];
      commands = [ "workbench.action.moveToLastChangeInEditor" ];
    }
    {
      before = [
        "["
        "Q"
      ];
      commands = [ "workbench.action.moveToFirstChangeInEditor" ];
    }

    {
      before = [
        "<leader>"
        "b"
        "a"
      ];
      commands = [ "workbench.action.openPreviousRecentlyUsedEditorInGroup" ];
    }
    {
      before = [
        "<leader>"
        "b"
        "d"
      ];
      commands = [ "workbench.action.closeActiveEditor" ];
    }
    {
      before = [
        "<leader>"
        "b"
        "D"
      ];
      commands = [ "workbench.action.revertAndCloseActiveEditor" ];
    }
    {
      before = [
        "<leader>"
        "b"
        "w"
      ];
      commands = [ "workbench.action.closeActiveEditor" ];
    }
    {
      before = [
        "<leader>"
        "b"
        "W"
      ];
      commands = [ "workbench.action.revertAndCloseActiveEditor" ];
    }

    {
      before = [
        "<leader>"
        "e"
        "d"
      ];
      commands = [ "workbench.view.explorer" ];
    }
    {
      before = [
        "<leader>"
        "e"
        "f"
      ];
      commands = [ "workbench.files.action.showActiveFileInExplorer" ];
    }
    {
      before = [
        "<leader>"
        "e"
        "n"
      ];
      commands = [ "workbench.action.showNotifications" ];
    }
    {
      before = [
        "<leader>"
        "e"
        "q"
      ];
      commands = [ "workbench.actions.view.problems" ];
    }

    {
      before = [
        "<leader>"
        "f"
        "f"
      ];
      commands = [ "workbench.action.quickOpen" ];
    }
    {
      before = [
        "<leader>"
        "f"
        "g"
      ];
      commands = [ "workbench.action.findInFiles" ];
    }
    {
      before = [
        "<leader>"
        "f"
        "G"
      ];
      commands = [ "workbench.action.findInFiles" ];
    }
    {
      before = [
        "<leader>"
        "f"
        "b"
      ];
      commands = [ "workbench.action.showAllEditors" ];
    }
    {
      before = [
        "<leader>"
        "f"
        "d"
      ];
      commands = [ "workbench.actions.view.problems" ];
    }
    {
      before = [
        "<leader>"
        "f"
        "D"
      ];
      commands = [ "workbench.action.problems.focus" ];
    }
    {
      before = [
        "<leader>"
        "f"
        "r"
      ];
      commands = [ "workbench.action.openRecent" ];
    }
    {
      before = [
        "<leader>"
        "f"
        "R"
      ];
      commands = [ "editor.action.goToReferences" ];
    }
    {
      before = [
        "<leader>"
        "f"
        "s"
      ];
      commands = [ "workbench.action.showAllSymbols" ];
    }
    {
      before = [
        "<leader>"
        "f"
        "S"
      ];
      commands = [ "workbench.action.gotoSymbol" ];
    }

    {
      before = [
        "<leader>"
        "g"
        "a"
      ];
      commands = [ "git.viewStagedChanges" ];
    }
    {
      before = [
        "<leader>"
        "g"
        "A"
      ];
      commands = [ "git.openChange" ];
    }
    {
      before = [
        "<leader>"
        "g"
        "c"
      ];
      commands = [ "git.commit" ];
    }
    {
      before = [
        "<leader>"
        "g"
        "C"
      ];
      commands = [ "git.commitAmend" ];
    }
    {
      before = [
        "<leader>"
        "g"
        "d"
      ];
      commands = [ "git.openAllChanges" ];
    }
    {
      before = [
        "<leader>"
        "g"
        "D"
      ];
      commands = [ "git.openChange" ];
    }
    {
      before = [
        "<leader>"
        "g"
        "o"
      ];
      commands = [ "git.openChange" ];
    }
    {
      before = [
        "<leader>"
        "g"
        "s"
      ];
      commands = [ "git.openChange" ];
    }

    {
      before = [
        "<leader>"
        "l"
        "a"
      ];
      commands = [ "editor.action.quickFix" ];
    }
    {
      before = [
        "<leader>"
        "l"
        "d"
      ];
      commands = [ "editor.action.showHover" ];
    }
    {
      before = [
        "<leader>"
        "l"
        "f"
      ];
      commands = [ "editor.action.formatDocument" ];
    }
    {
      before = [
        "<leader>"
        "l"
        "i"
      ];
      commands = [ "editor.action.goToImplementation" ];
    }
    {
      before = [
        "<leader>"
        "l"
        "h"
      ];
      commands = [ "editor.action.showHover" ];
    }
    {
      before = [
        "<leader>"
        "l"
        "r"
      ];
      commands = [ "editor.action.rename" ];
    }
    {
      before = [
        "<leader>"
        "l"
        "R"
      ];
      commands = [ "editor.action.goToReferences" ];
    }
    {
      before = [
        "<leader>"
        "l"
        "s"
      ];
      commands = [ "editor.action.revealDefinition" ];
    }
    {
      before = [
        "<leader>"
        "l"
        "t"
      ];
      commands = [ "editor.action.goToTypeDefinition" ];
    }

    {
      before = [
        "<leader>"
        "m"
        "t"
      ];
      commands = [ "editor.action.toggleMinimap" ];
    }

    {
      before = [
        "<leader>"
        "o"
        "r"
      ];
      commands = [ "workbench.action.evenEditorWidths" ];
    }
    {
      before = [
        "<leader>"
        "o"
        "t"
      ];
      commands = [ "editor.action.trimTrailingWhitespace" ];
    }
    {
      before = [
        "<leader>"
        "o"
        "z"
      ];
      commands = [ "workbench.action.toggleMaximizeEditorGroup" ];
    }

    {
      before = [
        "<leader>"
        "s"
        "n"
      ];
      commands = [ "workbench.action.saveWorkspaceAs" ];
    }
    {
      before = [
        "<leader>"
        "s"
        "r"
      ];
      commands = [ "workbench.action.openRecent" ];
    }

    {
      before = [
        "<leader>"
        "t"
        "t"
      ];
      commands = [ "workbench.action.terminal.newInActiveWorkspace" ];
    }
    {
      before = [
        "<leader>"
        "t"
        "T"
      ];
      commands = [ "workbench.action.terminal.split" ];
    }
  ];

  "vim.visualModeKeyBindingsNonRecursive" = [
    {
      before = [ "<C-h>" ];
      commands = [ "workbench.action.focusLeftGroup" ];
    }
    {
      before = [ "<C-j>" ];
      commands = [ "workbench.action.focusBelowGroup" ];
    }
    {
      before = [ "<C-k>" ];
      commands = [ "workbench.action.focusAboveGroup" ];
    }
    {
      before = [ "<C-l>" ];
      commands = [ "workbench.action.focusRightGroup" ];
    }

    {
      before = [ "<M-j>" ];
      commands = [ "editor.action.moveLinesDownAction" ];
    }
    {
      before = [ "<M-k>" ];
      commands = [ "editor.action.moveLinesUpAction" ];
    }

    {
      before = [ "<M-h>" ];
      commands = [ "editor.action.outdentLines" ];
    }
    {
      before = [ "<M-l>" ];
      commands = [ "editor.action.indentLines" ];
    }

    {
      before = [
        "<leader>"
        "l"
        "f"
      ];
      commands = [ "editor.action.formatSelection" ];
    }

    {
      before = [
        "<leader>"
        "g"
        "s"
      ];
      commands = [ "git.openChange" ];
    }
  ];

  "vim.insertModeKeyBindings" = [
    {
      before = [ "<C-s>" ];
      commands = [ ":w" ];
    }

    {
      before = [ "<M-h>" ];
      after = [ "<Left>" ];
    }
    {
      before = [ "<M-j>" ];
      after = [ "<Down>" ];
    }
    {
      before = [ "<M-k>" ];
      after = [ "<Up>" ];
    }
    {
      before = [ "<M-l>" ];
      after = [ "<Right>" ];
    }
  ];
}
