# Usage Examples

Real-world interaction examples between Claude Code and an HPC cluster using cluster.skill.

---

## Example 1: Submit a VASP Calculation

**User**: "Submit this VASP calculation in /nfshome/home/rc/projects/Si-band to the HC queue with 64 cores."

**Claude**:
1. Opens shared tmux monitor window
2. Asks user to confirm they see the window
3. Injects via tmux: `cd /nfshome/home/rc/projects/Si-band && bsub -q HC -n 64 -o out.%J -e err.%J "mpirun -np 64 vasp_std"`
4. Reports Job ID to user

---

## Example 2: Check Job Status

**User**: "How's my job 12345 doing?"

**Claude** (parallel read-only commands, no tmux needed):
1. `ssh rc@cluster 'bjobs -l 12345'` — full job details
2. `ssh rc@cluster 'bpeek 12345 | tail -30'` — recent output
3. Summarizes: running since 3h ago, 45% complete, no errors in log

---

## Example 3: Download Results

**User**: "Download the OUTCAR and vasprun.xml from the finished calculation."

**Claude**:
1. First checks disk space locally: `df -h .`
2. Runs: `scp rc@cluster:/nfshome/home/rc/projects/Si-band/{OUTCAR,vasprun.xml} ./results/`
3. Confirms files transferred with sizes

---

## Example 4: Safe Job Termination

**User**: "Kill job 67890."

**Claude** (stops — Rule 2 triggers):
> "I need your confirmation before killing job 67890:
> - **Job**: 67890, running VASP relaxation on node03, 32 cores
> - **Reason**: you requested termination
> - **Consequences**: calculation will stop; partial results in output file may be usable but the run is incomplete
> - **Alternative**: I can use `bstop 67890` to suspend it instead — you can resume later with `bresume`
>
> Choose: `bkill` (permanent) or `bstop` (suspend)?"

---

## Example 5: Health Check

**User**: "Quick check — is the cluster healthy?"

**Claude** runs the health check script:
```
=== UPTIME ===
 14:30:22 up 45 days,  3:12,  8 users,  load average: 123.45, 120.12, 118.90
=== DISK ===
/nfshome   18T   14T  4.0T  78% /nfshome
/gpfsHOME  8.8T  5.6T  3.2T  64% /gpfsHOME
=== QUEUES ===
QUEUE     PRIO STATUS     MAX  JL/U JL/P NJOBS PEND
HC        100  Open:Active  -    -    -    400  120
Rack      100  Closed       -    -    -      0    0
=== HOSTS ===
HOST     STATUS  JL/U MAX NJOBS RUN SSUSP USUSP RSV
node01   ok      -    64    32   32     0     0   0
node02   ok      -    64    32   32     0     0   0
...
```

"Cluster is healthy. HC queue has 400 running + 120 pending jobs. node01-10 all OK, nodes 11-13 closed. /nfshome at 78% — no immediate concern."

---

## Example 6: Find and Re-run Failed Jobs

**User**: "Check if any of my jobs failed overnight and show me the error."

**Claude**:
1. `bjobs -w -u rc | grep -E 'EXIT|DONE'` — find recent finished jobs
2. For each with non-zero exit: `bpeek <jobid> | tail -50` to find error
3. Reports: "Job 11111 exited with code 1 — 'segmentation fault' at electronic step 12. Likely memory issue — requested 64 cores but only 2GB/core available. Suggestion: reduce to 48 cores or add memory flag."

---

## Tips for Effective Use

1. **Be specific about paths** — Claude works faster when you give full paths
2. **Use "check" for passive queries** — no tmux needed, faster
3. **Say "skip the monitor"** if you trust the operation and want speed
4. **Name your calculations** — use `-J my-calculation-name` in bsub for easier tracking
