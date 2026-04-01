# Variables
TEX_FILE = main.tex
PDF_OUTPUT = main.pdf
LATEXCMD = pdflatex
LATEXFLAGS = -interaction=nonstopmode -halt-on-error

# Directories
BUILD_DIR = build
SRC_DIR = .

# Files to clean
CLEAN_EXTS = aux log out toc lof lot fls fdb_latexmk synctex.gz bbl blg

.PHONY: all build watch clean help

# Basic compilation
build:
	@mkdir -p $(BUILD_DIR)
	$(LATEXCMD) $(LATEXFLAGS) -output-directory=$(BUILD_DIR) $(SRC_DIR)/$(TEX_FILE)
	@cp $(BUILD_DIR)/$(PDF_OUTPUT) .
	@echo "PDF generated: $(PDF_OUTPUT)"

# Full compilation with multiple passes (for bibliography and references)
build-full:
	@mkdir -p $(BUILD_DIR)
	$(LATEXCMD) $(LATEXFLAGS) -output-directory=$(BUILD_DIR) $(SRC_DIR)/$(TEX_FILE)
	@if grep -q "\\\\cite\|\\\\ref\|\\\\label" $(SRC_DIR)/$(TEX_FILE); then \
		cd $(BUILD_DIR) && bibtex $(basename $(TEX_FILE)); \
	fi
	$(LATEXCMD) $(LATEXFLAGS) -output-directory=$(BUILD_DIR) $(SRC_DIR)/$(TEX_FILE)
	$(LATEXCMD) $(LATEXFLAGS) -output-directory=$(BUILD_DIR) $(SRC_DIR)/$(TEX_FILE)
	@cp $(BUILD_DIR)/$(PDF_OUTPUT) .
	@echo "PDF generated with references: $(PDF_OUTPUT)"

# Hot reload with inotifywait
watch:
	@echo "Watching changes in $(SRC_DIR)/*.tex..."
	@echo "Press Ctrl+C to stop"
	@while true; do \
		inotifywait -e modify -e create $(SRC_DIR)/*.tex 2>/dev/null && \
		clear && \
		echo "Change detected at $$(date +%H:%M:%S)" && \
		make build || echo "Compilation error"; \
	done

# Alternative hot reload with entr (more flexible)
watch-entr:
	@echo "Watching changes (entr)..."
	@find $(SRC_DIR) -name "*.tex" -o -name "*.bib" | entr -c make build

# Open PDF (requires a PDF viewer)
view:
	@if command -v evince >/dev/null 2>&1; then \
		evince $(PDF_OUTPUT) &; \
	elif command -v mupdf >/dev/null 2>&1; then \
		mupdf $(PDF_OUTPUT) &; \
	elif command -v okular >/dev/null 2>&1; then \
		okular $(PDF_OUTPUT) &; \
	else \
		echo "No PDF viewer found. Install evince, mupdf, or okular"; \
	fi

# Watch + View simultaneously
watch-view: view watch

# Clean generated files
clean:
	@rm -rf $(BUILD_DIR)
	@rm -f $(PDF_OUTPUT)
	@for ext in $(CLEAN_EXTS); do \
		rm -f *.$$ext; \
	done
	@echo "Directory cleaned"

# Help
help:
	@echo "Available commands:"
	@echo "  make build         - Compile LaTeX to PDF"
	@echo "  make build-full    - Compile with bibliography and references"
	@echo "  make watch         - Watch changes (hot reload with inotifywait)"
	@echo "  make watch-entr    - Watch changes (hot reload with entr)"
	@echo "  make view          - Open PDF in a viewer"
	@echo "  make watch-view    - Watch + open PDF simultaneously"
	@echo "  make clean         - Clean generated files"
	@echo "  make help          - Show this help"