# phiripp-skills

Mis skills de [Claude Code](https://claude.com/claude-code), una carpeta por skill.

| Skill | Para qué |
|---|---|
| [`commiteador`](commiteador/SKILL.md) | Revisa los cambios sin commitear y propone un mensaje en formato conventional commits. |
| [`commit-review`](commit-review/SKILL.md) | Revisión crítica de los cambios locales antes de commitear, citando fuentes reconocidas. |
| [`pr-maker`](pr-maker/SKILL.md) | Genera la descripción de la PR a partir de los commits y el diff contra `main`. |
| [`pr-review`](pr-review/SKILL.md) | Revisión crítica de la rama contra `main`, con el mismo criterio de citar fuentes. |
| [`claude-delegate`](claude-delegate/SKILL.md) | Delega la implementación a un segundo Claude corriendo al lado en Herdr. |

## Instalar

Claude Code carga las skills desde `~/.claude/skills/<nombre>/SKILL.md`. Con enlaces simbólicos, un `git pull` aquí las actualiza todas:

```sh
git clone https://github.com/Phiripp/phiripp-skills.git ~/Desktop/phiripp-skills
~/Desktop/phiripp-skills/install.sh
```

`install.sh` enlaza cada carpeta dentro de `~/.claude/skills/`. Si ya existe algo con ese nombre que no sea un enlace a este repo, no lo toca y avisa.
