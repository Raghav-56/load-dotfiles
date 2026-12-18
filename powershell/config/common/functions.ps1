# Generic helper functions.

# Create a private GitHub repository from the current directory and push it.
# Usage: ghnew [name]   (the name defaults to the directory name)
function ghnew {
    param(
        [string]$name = (Split-Path -Leaf (Get-Location))
    )

    # Start a repository first if there is none.
    if (-not (Test-Path ".git")) {
        git init
        git add .
        git commit -m "feat: initial commit"
    }

    gh repo create $name --private --source . --remote origin --push
}
