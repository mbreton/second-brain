# Plugin test cases

Each folder is a situation taken from a real error of the plugin, replayed on
a small fictional second brain (compartment "Acme", made-up people and links)
with the expected result. They check that a change to the skills does not
bring back an error that was already fixed.

| Case | Checks that… |
|---|---|
| `close-by-decision` | a sent email that settles the question closes the actions, with no "à cocher" ("to check off") |
| `close-by-indirect-proof` | a received encrypted file closes "transmettre la clé" ("send the key"), in all copies |
| `close-by-short-message` | "je confirme pour les deux" ("I confirm for both") is not discarded as noise and closes the action |
| `close-done-by-someone-else` | an action done by a colleague is closed |
| `owner-suggested-by-gemini` | a Gemini suggestion does not become an `@Moi` |
| `duplicate-by-subject` | a follow-up on the same blocker does not create a second action |
| `homonyms` | "Thomas" alone is attributed to neither of the two Thomases |
| `check-off-in-conversation` | "c'est fait" ("it's done") checks off all copies and regenerates *Actions ouvertes* |

## Run

From the repository root:

```bash
claude plugin eval ./second-brain --scaffold --allow-tools Write Edit Bash --no-publish
```

- `./second-brain` is a path: without `./`, the command uses the plugin
  installed on the machine (an older version) instead of the repository's;
- `--scaffold` creates each case's fictional vault (`fixture.sh`, which
  relies on `_lib/base.sh`);
- `--allow-tools Write Edit Bash` lets Claude write to this test vault
  (the run happens in a temporary folder, never in the real second brain);
- connectors (Gmail, Slack, Granola…) are not loaded during a run:
  the "received" items are given in the case's text.

For a quick try: `--case homonyms --runs 1 --ablation none`.

By default, each case runs 3 times with the plugin and 3 times without
(comparison), so 48 runs: expect several tens of minutes.

Results go to `evals/results/` (ignored by git).

## Before each push

The `.githooks/pre-push` hook, at the repository root, replays the cases before
each `git push` that changes `second-brain/skills`, `second-brain/evals` or the
plugin manifest. It does one pass per case, without the no-plugin comparison
(2 to 3 minutes), and blocks the push if any of them fails. A push that does
not touch the plugin (documentation, this README) goes out without tests.

- Enable after a clone (local setting, not versioned):
  `git config core.hooksPath .githooks`
- Push without tests, once: `git push --no-verify`
- Replay only one case: `SECOND_BRAIN_EVAL_CASE=homonyms git push`

A case can fail by chance, since Claude does not always answer the same
way: if one fails, read the report before concluding there is a regression,
and rerun it alone with `--runs 3`.
