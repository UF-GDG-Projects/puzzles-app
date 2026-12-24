/**
 * @license
 * Copyright 2023 Google LLC
 * SPDX-License-Identifier: Apache-2.0
 */

import * as Blockly from 'blockly';
import {blocks} from './blocks/text';
import {forBlock} from './generators/javascript';
import {javascriptGenerator} from 'blockly/javascript';
import {save, load} from './serialization';
import {toolbox} from './toolbox';
import './index.css';

// Register the blocks and generator with Blockly
Blockly.common.defineBlocks(blocks);
Object.assign(javascriptGenerator.forBlock, forBlock);

const ufgdgTheme = Blockly.Theme.defineTheme('ufgdg', {
  base: Blockly.Themes.Zelos,
  categoryStyles: {
    logic_category: {colour: '#2f64b0'},
    loop_category: {colour: '#7a44a8'},
    math_category: {colour: '#d9a867'},
    text_category: {colour: '#d9a867'},
    list_category: {colour: '#1f7a72'},
    variable_category: {colour: '#1f7a72'},
    procedure_category: {colour: '#ff6680'},
  },
  blockStyles: {
    logic_blocks: {
      colourPrimary: '#2f64b0',
      colourSecondary: '#6d93c8',
      colourTertiary: '#acc1df',
    },
    loop_blocks: {
      colourPrimary: '#7a44a8',
      colourSecondary: '#9b68c0',
      colourTertiary: '#c5a5e0',
    },
    math_blocks: {
      colourPrimary: '#d9a867',
      colourSecondary: '#e6c79c',
      colourTertiary: '#f2e6d1',
    },
    text_blocks: {
      colourPrimary: '#d9a867',
      colourSecondary: '#e6c79c',
      colourTertiary: '#f2e6d1',
    },
    list_blocks: {
      colourPrimary: '#1f7a72',
      colourSecondary: '#4f9d9d',
      colourTertiary: '#80c3c3',
    },
    variable_blocks: {
      colourPrimary: '#1f7a72',
      colourSecondary: '#4f9d9d',
      colourTertiary: '#80c3c3',
    },
    procedure_blocks: {
      colourPrimary: '#ff6680',
      colourSecondary: '#ff99b3',
      colourTertiary: '#ffccdd',
    },
  },
  componentStyles: {
    workspaceBackgroundColour: '#F7F8FC',
    toolboxBackgroundColour: '#FFFFFF',
    toolboxForegroundColour: '#17233C',
    flyoutBackgroundColour: '#EEF2FA',
    flyoutForegroundColour: '#17233C',
    flyoutOpacity: 1,
    scrollbarColour: '#0021A5',
    scrollbarOpacity: 0.35,
    insertionMarkerColour: '#FA4616',
    insertionMarkerOpacity: 0.35,
    cursorColour: '#FA4616',
    blackBackground: '#17233C',
  },
  fontStyle: {
    family: 'Arial, sans-serif',
    weight: '600',
    size: 12,
  },
});

// Set up UI elements and inject Blockly
const codeDiv = document.getElementById('generatedCode').firstChild;
const outputDiv = document.getElementById('output');
const blocklyDiv = document.getElementById('blocklyDiv');
const ws = Blockly.inject(blocklyDiv, {
  toolbox,
  renderer: 'zelos',
  // rendererOverrides: {
  //   CORNER_RADIUS: 10,
  // },
  theme: ufgdgTheme,
});

// This function resets the code and output divs, shows the
// generated code from the workspace, and evals the code.
// In a real application, you probably shouldn't use `eval`.
const runCode = () => {
  const code = javascriptGenerator.workspaceToCode(ws);
  codeDiv.innerText = code;

  outputDiv.innerHTML = '';

  // Wrap `eval` in a `try/catch` so that any runtime errors are
  // logged to the console, instead of failing quietly.
  try {
    eval(code);
  } catch (error) {
    console.log(error);
  }
};

// Load the initial state from storage and run the code.
load(ws);
runCode();

// Every time the workspace changes state, save the changes to storage.
ws.addChangeListener((e) => {
  // UI events are things like scrolling, zooming, etc.
  // No need to save after one of these.
  if (e.isUiEvent) return;
  save(ws);
});

// Whenever the workspace changes meaningfully, run the code again.
ws.addChangeListener((e) => {
  // Don't run the code when the workspace finishes loading; we're
  // already running it once when the application starts.
  // Don't run the code during drags; we might have invalid state.
  if (
    e.isUiEvent ||
    e.type == Blockly.Events.FINISHED_LOADING ||
    ws.isDragging()
  ) {
    return;
  }
  runCode();
});