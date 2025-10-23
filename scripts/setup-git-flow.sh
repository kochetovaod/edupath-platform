#!/bin/bash
# scripts/setup-git-flow.sh

# Main branches
git checkout -b develop

# Feature branches convention
echo "Feature branches: feature/{issue-number}-{short-description}"
echo "Hotfix branches: hotfix/{version}-{issue-number}"
echo "Release branches: release/{version}"

# Git hooks setup
mkdir -p .githooks
cat > .githooks/pre-commit << 'EOF'
#!/bin/bash
# Pre-commit hook for code quality

echo "Running pre-commit checks..."

# Check for TODO and FIXME comments
if git diff --cached --name-only | xargs grep -n "TODO\|FIXME"; then
    echo "Warning: TODO/FIXME comments found"
fi

# Java specific checks
if git diff --cached --name-only | grep -E "\.java$"; then
    echo "Running Java spotless check..."
    # Add spotless check here
fi
EOF

chmod +x .githooks/pre-commit
git config core.hooksPath .githooks

echo "Git flow setup completed!"
echo "Current branches:"
git branch -a