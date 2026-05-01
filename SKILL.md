---
name: cluster.skill
description: "Use this skill whenever you need to connect to, submit jobs to, or manage an HPC cluster. Triggers include: running/submitting VASP, QE, LAMMPS calculations; checking job/queue/node status; transferring files to/from the cluster; checking cluster software environment (compilers, MPI, libraries); troubleshooting cluster jobs. Supports LSF (IBM Platform LSF) as the job scheduler."
---

# HPC Cluster Skill

A Claude Code skill for AI-assisted HPC cluster management. This skill teaches Claude how to interact with your cluster safely and effectively — including a tmux-based shared monitoring terminal so you can watch every command in real time.

---

## ⚠️ Mandatory Rules (violating = red line)

### Rule 1: Open Shared tmux Monitor Before Any Cluster Operation

All cluster commands must be executed in a shared tmux session so the user can see every step in real time.

**Step 1 — Ensure tmux session exists**:
```bash
ssh <your-username>@<your-cluster-ip> 'tmux has-session -t claude-monitor 2>/dev/null || tmux new-session -d -s claude-monitor'
```

**Step 2 — Open terminal and attach to tmux session** (Linux/macOS example):
```bash
# Terminal with tmux attach
x-terminal-emulator -e bash -c "ssh -t <your-username>@<your-cluster-ip> 'tmux attach -t claude-monitor 2>/dev/null || tmux new-session -s claude-monitor'; read -p 'Press Enter to close...'" &
```

Windows (mintty) example:
```bash
mintty --title "Cluster Monitor" -o Columns=160 -o Rows=48 -e bash -c "ssh -t <your-username>@<your-cluster-ip> 'tmux attach -t claude-monitor 2>/dev/null || tmux new-session -s claude-monitor'; read -p 'Press Enter to close...'" &
```

**Step 3 — Ask the user** if they can see the window. If not, have them manually run:
```bash
ssh <your-username>@<your-cluster-ip> -t "tmux attach -t claude-monitor"
```

**Step 4 — All cluster commands must be injected via tmux send-keys** (so the user sees them):
```bash
ssh <your-username>@<your-cluster-ip> 'tmux send-keys -t claude-monitor "actual-command" Enter'
```

**Step 5 — Report** each step to the user with command and result summary.

**Important**: Read-only queries (`bjobs`, `bhosts`, `cat`, `ls`, etc.) can be executed directly via `ssh` in parallel. But any write operation must go through tmux send-keys only, ensuring user auditability.

If the user says they don't need the monitoring terminal, you may skip it. But Rule 2 is non-skippable.

**Why**: The tmux shared session lets the user watch every command executed on the cluster — auditable and interruptible.

### Rule 2: Destructive Operations Require User Confirmation

Before executing **any** destructive operation (including but not limited to: `rm`, `rmdir`, `rm -rf`, `bkill`, `bkill -r`, `mv` with overwrite, redirect overwrite `>`, file/directory deletion), you MUST:

1. **Stop** — do not proceed directly
2. Clearly explain to the user:
   - The **specific object** to delete/terminate (path, Job ID, filename)
   - The **reason** for deletion
   - The **consequences** (recoverable? scope of impact?)
   - If there is a safer alternative, proactively propose it (e.g., `bstop` instead of `bkill`, move to temp directory first)
3. **Wait for explicit user confirmation** before executing

**Why**: Cluster data is irreplaceable. Any deletion can cause irreversible academic data loss. Ask once more, delete nothing extra.

---

## Connection

```bash
ssh <your-username>@<your-cluster-ip>
# Passwordless login recommended (ED25519 key)
```

| Item | Value |
|------|-------|
| External IP | `<your-cluster-ip>:22` |
| Username | `<your-username>` |
| Key | `~/.ssh/id_ed25519` (ED25519) |
| Master node | `<master-node-hostname>` |
| OS | (your cluster OS) |

### SSH Key Setup (if not already done)

```bash
# On your local machine
ssh-keygen -t ed25519 -C "cluster-access"
ssh-copy-id <your-username>@<your-cluster-ip>
```

---

## Storage

| Mount | Type | Space | Path |
|-------|------|-------|------|
| `/nfshome` | NFS | (your capacity) | Home directories |
| `/gpfsHOME` | GPFS | (your capacity) | Software + scheduler |
| `/home` | Local | (your capacity) | Fallback home |
| `/` | Local | (your capacity) | System root |

User home: `/nfshome/home/<your-username>/`

---

## LSF Job System

### Essential Commands

```bash
source <path-to-lsf-profile>    # Source LSF environment first
bjobs -w    # List all jobs (wide format)
bjobs -l <jobid>   # Job details
bqueues     # Queue status
bhosts      # Node status
bhist <jobid>      # Job history
bkill <jobid>      # Kill job
bpeek <jobid>      # Peek job output
lsload      # Node load
```

### Queue Configuration (example)

| Queue | Prio | Hosts | CPU | RAM | Status |
|-------|------|-------|-----|-----|--------|
| **HC** | 100 | node01–node13 | Xeon Platinum 8488C @ 2.40GHz | 512GB DDR5 | Active |
| Rack | 100 | rack01–rack08 | E5-2640 v2 / E5-2630 v3 | 96GB DDR4 | Unavailable |
| Interactive | 30 | Any | - | - | Interactive only |

**Customize this table** with your cluster's actual queues and resources.

### Job Submission Examples

```bash
# Serial job
bsub -q HC -o out.%J -e err.%J my_program

# Parallel job (e.g., VASP with 64 cores)
bsub -q HC -n 64 -o out.%J -e err.%J "mpirun -np 64 vasp_std"

# Interactive job
bsub -q interactive -I -n 4 bash
```

### LSF Enforcement Settings

```
LSB_RESOURCE_ENFORCE="memory"    # Memory limit enforcement
LSF_STRICT_RESREQ=Y              # Strict resource requirement syntax
```

---

## Software Stack (reference template)

### Compilers

| Compiler | Path | Notes |
|----------|------|-------|
| GCC 13.4.0 | `<path-to-gcc>` | Self-compiled |
| Intel 2016 | `<path-to-intel>` | Default module |
| Intel 2017 | `<path-to-intel>` | |

### MPI

| MPI | Path |
|-----|------|
| Intel MPI | `<path-to-intel-mpi>` |

### Scientific Libraries

| Library | Path |
|---------|------|
| OpenBLAS | `<path-to-openblas>` |
| FFTW | `<path-to-fftw>` |
| ELPA | `<path-to-elpa>` |
| HDF5 | `<path-to-hdf5>` |
| ScaLAPACK | `<path-to-scalapack>` |

### Applications

| App | Versions | Path |
|-----|----------|------|
| VASP | (your versions) | `<path-to-vasp>` |
| QE | (your versions) | `<path-to-qe>` |
| LAMMPS | (your version) | `<path-to-lammps>` |
| USPEX | (your version) | `<path-to-uspex>` |
| MATLAB | (your version) | `<path-to-matlab>` |
| BoltzTraP | (your version) | `<path-to-boltztrap>` |
| ShengBTE | - | `<path-to-shengbte>` |
| Wannier90 | (your versions) | `<path-to-wannier90>` |

---

## Network & Hosts (example)

Internal network topology reference:

```
<master-node>    <internal-ip>
<compute-01>     <internal-ip>
<compute-02>     <internal-ip>
...
<storage>        <internal-ip>
```

---

## User Environment (~/.bashrc)

Key settings to document:

```bash
export OMP_NUM_THREADS=1
export LD_PRELOAD=<path-to-libgfortran>
export TZ=Asia/Shanghai
export PATH=<your-bin-dir>:$PATH

# Module loads
module load gcc/<version> openblas/<version> scalapack/<version> ...
```

---

## Quick Health Check

```bash
ssh <your-username>@<your-cluster-ip> '
echo "=== UPTIME ===" && uptime
echo "=== DISK ===" && df -h / /home /nfshome /gpfsHOME 2>/dev/null
echo "=== QUEUES ===" && source <lsf-profile> 2>/dev/null; bqueues 2>/dev/null
echo "=== HOSTS ===" && bhosts 2>/dev/null | head -20
'
```

---

## Customizing This Skill for Your Cluster

1. **Fork/copy** this skill file to `.claude/skills/<your-cluster-name>/SKILL.md`
2. **Replace** all `<placeholder>` values with your actual cluster details
3. **Update** the queue table, software paths, and network topology
4. **Test** the tmux monitoring workflow with a simple `ls` command
5. **Adjust** the mandatory rules if your cluster has different safety requirements
