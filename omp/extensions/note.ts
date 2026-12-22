// /note <text> pins a line above the input box, e.g. "waiting for Luke to check".
// The model never sees it. The next prompt sent to the agent clears it, and so does a bare /note.
// Inside herdr the note is also written to $XDG_STATE_HOME/omp-notes/<pane id>, where
// herdr/radar-hook.js picks it up and shows it before the agent's title in the sidebar.
import * as fs from "node:fs";
import * as os from "node:os";
import * as path from "node:path";
import type { ExtensionAPI } from "@oh-my-pi/pi-coding-agent";

const WIDGET = "note";

// A nested omp (started from a parent session's shell, marked OMPCODE=1) shares the parent's
// pane id, so only the pane's own omp publishes.
const paneId = process.env.OMPCODE === "1" ? undefined : process.env.HERDR_PANE_ID;
const noteFile = paneId
  ? path.join(process.env.XDG_STATE_HOME || path.join(os.homedir(), ".local", "state"), "omp-notes", paneId)
  : undefined;

function publish(text: string): void {
  if (!noteFile) return;
  if (text) {
    fs.mkdirSync(path.dirname(noteFile), { recursive: true });
    fs.writeFileSync(noteFile, text);
  } else {
    fs.rmSync(noteFile, { force: true });
  }
}

export default function note(pi: ExtensionAPI) {
  let shown = false;
  // A note left behind by an omp that died without shutting down belongs to no session.
  publish("");

  pi.registerCommand("note", {
    description: "Pin a note above the input until the next prompt; no text clears it",
    handler: async (args, ctx) => {
      const text = args.trim();
      shown = text !== "";
      ctx.ui.setWidget(WIDGET, shown ? [ctx.ui.theme.fg("warning", `\x1b[1m● ${text}\x1b[22m`)] : undefined);
      publish(text);
    },
  });

  pi.on("before_agent_start", async (event, ctx) => {
    if (!shown || event.reason !== "prompt") return;
    shown = false;
    ctx.ui.setWidget(WIDGET, undefined);
    publish("");
  });

  pi.on("session_shutdown", () => {
    if (shown) publish("");
  });
}
