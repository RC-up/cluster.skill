# cluster.skill — AI-Assisted HPC Cluster Management

[English](#english) | [中文](#chinese)

---

<a id="english"></a>
## English

A Claude Code skill that teaches Claude how to safely operate your HPC cluster — with a shared tmux monitoring terminal so you can watch every command in real time.

### What It Does

cluster.skill transforms Claude Code into an HPC cluster operator. Claude can:

- **Connect** to your cluster via SSH (passwordless, ED25519)
- **Submit & monitor** LSF jobs (VASP, QE, LAMMPS, and more)
- **Check** queue status, node availability, disk usage
- **Transfer** files between local and cluster storage
- **Troubleshoot** failed jobs using logs and environment info
- **Manage** software modules, compilers, and MPI environments

### Key Feature: Shared tmux Monitoring

Every cluster command Claude executes is **visible to you in real time** through a shared tmux session. You can:

- 👀 Watch every command as it runs
- ⏸️ Intervene if something looks wrong
- 📋 Audit the full session history

This is **not** a black-box agent — it's a co-pilot you can supervise.

### Safety First

Two mandatory rules Claude cannot violate:

1. **All write operations go through the visible tmux session** — no hidden commands
2. **Any destructive operation (`rm`, `bkill`, etc.) requires your explicit confirmation** — Claude describes exactly what, why, and the consequences before asking

### Quick Start

```bash
# 1. Copy the skill to your Claude Code skills directory
cp SKILL.md ~/.claude/skills/my-cluster/SKILL.md

# 2. Edit the SKILL.md with your cluster details
#    Replace <your-cluster-ip>, <your-username>, paths, queues, etc.

# 3. Start Claude Code and just talk about your cluster
#    Claude will auto-load the skill when you mention HPC topics
```

### Requirements

- **Local**: Claude Code, SSH client, `tmux` (optional but recommended)
- **Cluster**: SSH access (passwordless recommended), LSF job scheduler, `tmux`

### Skill Triggers

Claude auto-loads this skill when you mention:
- Running/submitting calculations (VASP, QE, LAMMPS, etc.)
- Checking job/queue/node status
- Transferring files to/from the cluster
- Cluster software environment questions
- Troubleshooting failed jobs

### Project Structure

```
cluster.skill/
├── SKILL.md                # The skill definition (the core file)
├── README.md               # This file
├── LICENSE                 # MIT License
├── .gitignore
├── docs/
│   └── usage-examples.md   # Real-world usage examples
└── scripts/
    └── health-check.sh     # Quick cluster health check script
```

### Real-World Use Case

> "Check if my VASP calculation on the cluster has finished, and if so, download the OUTCAR."

Claude will: open the tmux monitor → `bjobs` to check status → if done, `cat` the OUTCAR tail to verify → report results → offer to download the file with `scp`.

---

<a id="chinese"></a>
## 中文

将 Claude Code 变成 HPC 集群操作员的技能文件。Claude 通过共享 tmux 终端操作集群，你可以实时看到每一条命令。

### 能做什么

- **连接**集群（SSH 免密登录）
- **提交和监控** LSF 作业（VASP、QE、LAMMPS 等）
- **查看**队列状态、节点可用性、磁盘使用
- **传输**文件（本地 ↔ 集群）
- **排查**失败的作业
- **管理**软件模块、编译器、MPI 环境

### 核心机制：共享 tmux 监控

Claude 执行的每条集群命令**你都能实时看到**。这不是黑盒 agent，而是可监督的副驾驶。

### 安全红线

1. 所有写操作通过可见的 tmux 会话执行
2. 任何删除操作必须经你明确确认

### 快速开始

```bash
# 1. 复制 skill 到 Claude Code skills 目录
cp SKILL.md ~/.claude/skills/my-cluster/SKILL.md

# 2. 编辑 SKILL.md，填入你的集群信息
#    替换 <your-cluster-ip>、<your-username>、路径、队列等

# 3. 启动 Claude Code，自然地聊起集群话题即可
```

### 触发关键词

提到以下话题时自动加载：提交计算、查看作业、传输文件、集群环境、排查故障。

---

## License

MIT — use it, modify it, share it. See [LICENSE](LICENSE).

## Contributing

This is a template skill. The best contribution is adapting it for your own cluster and sharing what you learned. PRs welcome for:
- Support for other schedulers (Slurm, PBS/Torque, SGE)
- Additional HPC application presets
- Platform-specific improvements (Windows/macOS terminal integration)
