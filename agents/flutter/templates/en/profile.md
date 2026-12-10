# Profile

> **What belongs to whoever works in this folder.** The agent reads it at the start of every
> session, and so do its tools. It is changed by hand when something changes; the setup doesn't touch
> it again.

- **Name:** {name}
- **Role:** {role}
- **Language:** {language}
- **Agents:** {agents}
- **Accounts:** {accounts}
- **Terminal:** {terminal}
- **Editor:** {editor}
- **Folder:** {folder}
- **GitHub:** {github}

## What each field means

- **Role**: `maintains` if they merge into the integration branches; `contributes` if they work on
  their fork and open pull requests (the method, §4 septies).
- **Language**: the one the agent speaks to them in and writes what the person reads in.
- **Agents**: the ones they use in this folder; the setup creates the index files of each.
- **Accounts**: if they use several accounts of an agent, each email with the prefix it signs the log
  with (`a: <email>, b: <email>`).
- **Terminal**: the one they paste the commands the agent gives them into (the method, §4 quinquies).
