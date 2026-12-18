# Generic aliases. eza replaces ls when it is installed.

if (Get-Command eza -CommandType Application -ErrorAction SilentlyContinue) {
    # The built-in "ls" alias would win over a function of the same name.
    if (Test-Path Alias:\ls) { Remove-Item Alias:\ls -Force }

    function ls { eza $args }
    function ll { eza -l --icons $args }
    function la { eza -a --icons $args }
    function lla { eza -la --icons $args }
}
