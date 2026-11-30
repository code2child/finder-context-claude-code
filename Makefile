.PHONY: build install package uninstall clean

build:
	@./scripts/build.sh

install:
	@./scripts/install.sh

package:
	@./scripts/package.sh

uninstall:
	@./scripts/uninstall.sh

clean:
	@rm -rf build dist
