#!/usr/bin/env bash
# Requer: gh (GitHub CLI) autenticado e repo clonado
set -euo pipefail

REPO="${1:-.}"
cd "$REPO"

# Labels
gh label create "user-story" -c "#0366d6" -d "História de usuário" || true
gh label create "bug" -c "#d73a4a" -d "Defeito" || true
gh label create "enhancement" -c "#a2eeef" -d "Melhoria" || true
gh label create "technical-debt" -c "#6f42c1" -d "Dívida técnica" || true
gh label create "backlog" -c "#0e8a16" -d "Backlog" || true
gh label create "sprint-1" -c "#fbca04" -d "Sprint 1" || true

# Milestone (10 dias a partir de hoje)
if command -v gdate >/dev/null 2>&1; then
  END_DATE=$(gdate -d "+10 days" +%Y-%m-%d)
else
  END_DATE=$(date -d "+10 days" +%Y-%m-%d)
fi
gh api repos/:owner/:repo/milestones -f title='Sprint 1' -f state=open -f due_on="${END_DATE}T23:59:00Z" >/dev/null || true

# Issues via CSV
while IFS=, read -r title labels body; do
  [[ "$title" == "title" ]] && continue
  gh issue create --title "$title" --labels "$labels" --body "$body" --milestone "Sprint 1" >/dev/null
done < issues.csv
