{ pkgs, ... }:

let
  review = pkgs.writeShellApplication {
    name = "gh-review";
    runtimeInputs = with pkgs; [ coreutils gh git ];
    text = ''
      if [ "$#" -ne 2 ] || [[ ! "$1" =~ ^[a-zA-Z0-9_.-]+/[a-zA-Z0-9_.-]+$ ]] || [[ ! "$2" =~ ^[0-9]+$ ]]; then
        printf 'Usage: gh-review OWNER/REPO PR_NUMBER\n' >&2
        exit 1
      fi

      repo="$1"
      number="$2"
      root="''${GH_REVIEW_ROOT:-$HOME/reviews}"
      checkout="$root/repos/$repo"
      worktree="$root/worktrees/$repo/pr-$number"

      if [ ! -d "$checkout" ]; then
        mkdir -p "$(dirname "$checkout")"
        gh repo clone "$repo" "$checkout" -- --no-checkout
      fi

      if [ ! -d "$worktree" ]; then
        mkdir -p "$(dirname "$worktree")"
        git -C "$checkout" fetch origin "refs/pull/$number/head"
        git -C "$checkout" worktree add --detach "$worktree" FETCH_HEAD
      fi

      cd "$worktree"
      exec nvim "+Octo https://github.com/$repo/pull/$number"
    '';
  };
  reviewCount = pkgs.writeShellApplication {
    name = "gh-pr-count";
    runtimeInputs = [ pkgs.gh ];
    text = ''
      count=$(gh search prs --review-requested=@me --state=open --limit 1000 --json number --jq 'length' 2>/dev/null) || count="?"
      printf 'PR reviews: %s\n' "$count"
    '';
  };
in
{
  home.packages = [ pkgs.gh-dash review reviewCount ];

  xdg.dataFile."gh/extensions/gh-dash/gh-dash".source = "${pkgs.gh-dash}/bin/gh-dash";

  xdg.configFile."gh-dash/config.yml".text = ''
    prSections:
      - title: Review requests
        filters: is:open review-requested:@me
      - title: Ecosurety PRs
        filters: is:open org:Ecosurety-Technical-Team
      - title: My PRs
        filters: is:open author:@me
    keybindings:
      prs:
        - key: R
          name: Review in Neovim
          command: ${review}/bin/gh-review '{{.RepoName}}' '{{.PrNumber}}'
  '';
}
