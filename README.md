# skills

A personal collection of agent skills kept in one place. Each skill lives under `skills/` with its own `SKILL.md`, license, and source notes.

## Skills

| Skill | What it does |
| --- | --- |
| [pr-raise-review](skills/pr-raise-review) | Combines PR creation and PR review into one workflow. It can draft/create a high-quality PR summary from branch diff + checks, and review a PR with severity-ranked findings (and optionally post approve/comment/request-changes via `gh`). |
| [resolve-pr-comments](skills/resolve-pr-comments) | Auto-closes every unresolved review thread on a GitHub PR via `gh`: replies "auto closed" on each thread, then resolves it. |
| [visual-plan](skills/visual-plan) | Turns ordinary text plans into rich interactive visual plans with diagrams, file maps, annotated code, open questions, and optional UI/prototype review. |
| [visual-recap](skills/visual-recap) | Turns a PR/branch/commit diff into an interactive visual recap with file maps, diagrams, API/schema summaries, annotated diffs, and focused review notes. |
| [visual-primer](skills/visual-primer) | Explains how something works (implementation, logic, flow, algorithm, state machine, system design, LLD) as an interactive primer page: step-through diagram, scenarios, live readouts, linked real code, and a recap. Inspired by the dilum.dev primers. |
| [Hallmark](https://www.usehallmark.com/) | Design skill for websites and new pages that helps coding agents create polished, distinctive interfaces. Install with `npx skills add nutlope/hallmark -g`. |
| [Archify](https://github.com/tt-a1i/archify) | Turns any idea, plan, or codebase into an interactive diagram or one-page answer: 10 diagram types, architecture diagnosis, story videos, and PR walkthroughs. Install with `npx skills add tt-a1i/archify -g`. |
| [Resume Skills](https://www.skills.sh/paramchoudhary/resumeskills) | A pack of 20 job-search skills: resume tailoring, ATS optimisation, bullet writing and quantifying, JD analysis, cover letters, application-form answers, LinkedIn, interview prep, cold emails, salary negotiation and offer comparison. Install with `npx skills add paramchoudhary/resumeskills -g`. |
| [ADR Skill](https://github.com/vercel/ai/blob/main/skills/adr-skill/SKILL.md) | Creates, updates, and consults Architecture Decision Records: captures what was decided and why, checks planned changes against accepted decisions, and bootstraps an ADR log in repos without one. From Vercel's AI SDK repo. Install with `npx skills add vercel/ai --skill adr-skill -g`. |
| [Humanizer](https://www.skills.sh/blader/humanizer) | Rewrites AI-sounding prose so it reads like a person wrote it: cuts filler, checks 26 patterns from Wikipedia's "Signs of AI writing", and can match your voice from a writing sample. Install with `npx skills add blader/humanizer -g`. |

## Use in your projects

Run from your project root:

```sh
# see what's available
npx skills add <your-github-username>/<this-repo> --list

# install this skill
npx skills add <your-github-username>/<this-repo> --skill pr-raise-review -y
npx skills add <your-github-username>/<this-repo> --skill resolve-pr-comments -y
npx skills add <your-github-username>/<this-repo> --skill visual-plan -y
npx skills add <your-github-username>/<this-repo> --skill visual-recap -y
npx skills add <your-github-username>/<this-repo> --skill visual-primer -y

# update installed skills
npx skills update -p -y

# list or remove installed skills
npx skills list
npx skills remove pr-raise-review
```

## Adding more skills

1. Add a folder under `skills/<skill-name>/`.
2. Include `SKILL.md`.
3. Include `LICENSE`.
4. Include `SOURCE.md` with origin + changes.
5. Add a row to the Skills table above.

## License

Each skill keeps its own license in its folder.
