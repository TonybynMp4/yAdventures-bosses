# yAdventures-bosses

Datapack + resource pack for Minecraft Java 26.4 (data pack format 129, resource pack format 104),
built with Sandstone: sources in `src/`, hand-maintained files in `resources/`, vanilla files in
`vendor/`. `bun run build` writes both packs to `.sandstone/output/`.

Personal use only: it contains content ported from Friends & Foes, so don't publish it.

- Commits: [Conventional Commits](https://www.conventionalcommits.org) (`feat:`, `fix:`, `test:`,
  `ci:`, `docs:`, `chore:`...), checked by commitlint (`commitlint.config.ts`). `bun install` sets up
  [prek](https://prek.j178.dev) hooks (`.pre-commit-config.yaml`): commitlint on each message, file
  checks (actionlint, shellcheck, JSON/YAML, whitespace) on commit and in `prek.yml` in CI, and a
  signature check on push (`check-signed-commit` runs `git verify-commit`, so SSH signing also needs
  `gpg.ssh.allowedSignersFile`); `commitlint.yml` checks pushes to main, PR commits and PR titles (squash merges use the title).
  GitHub doesn't need an allowed-signers file to show commits as verified, but `git verify-commit`
  does. Set it up once for an SSH key:

  ```sh
  mkdir -p ~/.config/git
  echo "$(git config user.email) namespaces=\"git\" $(cat ~/.ssh/id_ed25519.pub)" >> ~/.config/git/allowed_signers
  git config --global gpg.ssh.allowedSignersFile ~/.config/git/allowed_signers
  ```

## Sources of information

Use these as the references for Minecraft and datapack/resource pack work, and check them
before relying on memory — data-driven mechanics change a lot between versions:

- [datapack.wiki](https://datapack.wiki) — datapack/resource pack guides and concepts
  (commands, functions, recipes, custom items, worldgen, breaking changes between versions).
- [minecraft.wiki](https://minecraft.wiki) — game mechanics and exact file formats
  (e.g. [Data component format](https://minecraft.wiki/w/Data_component_format),
  [Recipe](https://minecraft.wiki/w/Recipe_(Java_Edition)), entity and item pages).

When the two disagree or are vague, prefer minecraft.wiki for exact formats, and confirm
against the game itself (a test server, or the decompiled 26.4 jar) when it matters.
