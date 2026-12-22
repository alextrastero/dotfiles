'use strict';

// herdr-radar render hook (`render_hook` in the plugin's config.toml): puts a pane's
// omp /note in front of its title in the agents sidebar, so a narrow sidebar clips the
// title rather than the note. omp/extensions/note.ts writes the note to
// $XDG_STATE_HOME/omp-notes/<pane id> and removes the file when the note clears.

const fs = require('node:fs');
const os = require('node:os');
const path = require('node:path');

const notesDir = path.join(process.env.XDG_STATE_HOME || path.join(os.homedir(), '.local', 'state'), 'omp-notes');

function title(text, paneId) {
  let note;
  try {
    note = fs.readFileSync(path.join(notesDir, paneId), 'utf8');
  } catch {
    return text;
  }
  return note ? `● ${note} · ${text}` : text;
}

module.exports = { title };
