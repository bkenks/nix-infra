package scripts

import (
	"context"

	"dagger.io/dagger/core"
)

type Scripts struct {
	// Image the build runs on.
	BaseImageAddress string

	// +private
	Source *core.Directory
}

func New(
	ws *core.Workspace,
	// +default="alpine:3.21"
	baseImageAddress string,
) *Scripts {
	return &Scripts{
		BaseImageAddress: baseImageAddress,
		Source: ws.Directory("/", core.WorkspaceDirectoryOpts{
			Exclude: []string{"**/.git", "**/.dagger", "**/vendor"},
		}),
	}
}

// A container with the source mounted, ready to build on.
func (m *Scripts) Container() *core.Container {
	return core.NewContainer().
		From(m.BaseImageAddress).
		WithDirectory("/src", m.Source).
		WithWorkdir("/src")
}

// Run any shell command in the base container and return its output.
func (m *Scripts) Run(
	ctx context.Context,
	// Shell command to run, e.g. "ls -la bin"
	cmd string,
) (string, error) {
	return m.Container().
		WithExec([]string{"sh", "-c", cmd}).
		Stdout(ctx)
}

// Lint the shell scripts in bin/.
//
// +check
func (m *Scripts) Shellcheck(ctx context.Context) error {
	_, err := core.NewContainer().
		From("koalaman/shellcheck-alpine:v0.10.0").
		WithDirectory("/src", m.Source).
		WithWorkdir("/src").
		WithExec([]string{"sh", "-c", "shellcheck bin/*.sh"}).
		Sync(ctx) // a non-zero exit fails the check
	return err
}

// // Format every .nix file with nixfmt.
// //
// // +generate
// func (m *Scripts) Fmt() *core.Changeset {
// 	formatted := core.NewContainer().
// 		From("nixos/nix:2.28.3").
// 		WithEnvVariable("NIX_CONFIG", "experimental-features = nix-command flakes").
// 		WithDirectory("/src", m.Source).
// 		WithWorkdir("/src").
// 		WithExec([]string{"sh", "-c", "find . -name '*.nix' -exec nix run nixpkgs#nixfmt -- {} +"}).
// 		Directory("/src")
// 	return formatted.Changes(m.Source) // the diff, shown for review before it's applied
// }

func (m *Scripts) Fmt() *core.Changeset {
	formatted := core.NewContainer().
		From("nixos/nix:2.28.3").
		WithEnvVariable("NIX_CONFIG", "experimental-features = nix-command flakes").
		// install nixfmt BEFORE adding the source, so this step stays cached
		WithExec([]string{"nix", "profile", "install", "nixpkgs#nixfmt"}).
		WithDirectory("/src", m.Source).
		WithWorkdir("/src").
		WithExec([]string{"sh", "-c", "find . -name '*.nix' -exec nixfmt {} +"}).
		Directory("/src")
	return formatted.Changes(m.Source)
}
