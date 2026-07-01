# Remove empty scaffolding dirs the generator leaves (git can't track them, so
# the committed fixtures have none either). -depth + -delete prunes nested
# empties in a single pass.
PRUNE_EMPTY = find zsdoc -depth -type d -empty -delete

test: nested real-zsyh cross-calls linecont

.PHONY: linecont
linecont: ../zsd ../zsd-transform ../zsd-detect ../zsd-to-adoc linecont.zsh
	@echo "=== Testing: linecont.zsh (backslash line-continuation) ==="
	rm -rf zsdoc
	../zsd -q linecont.zsh
	@zsh -c 'exit 0' || { echo "Zsh unavailable, cannot test if scripts compile (linecont.zsh)"; exit 1; }
	@zsh -c 'zcompile "zsdoc/data/bodies/linecont.zsh" 2>/dev/null || echo "Error compiling script body"'
	@zsh -c 'zcompile "zsdoc/data/functions/linecont.zsh/plain" 2>/dev/null || echo "Error compiling function: plain"'
	@zsh -c 'zcompile "zsdoc/data/functions/linecont.zsh/spread" 2>/dev/null || echo "Error compiling function: spread"'
	@find zsdoc/data/functions zsdoc/data/bodies -iname '*.zwc' -exec rm -f \{\} \;
	@$(PRUNE_EMPTY)
	diff -r zsdoc linecont
	@echo

.PHONY: nested
nested: ../zsd ../zsd-transform ../zsd-detect ../zsd-to-adoc nested.zsh
	@echo "=== Testing: nested.zsh ==="
	rm -rf zsdoc
	../zsd -q nested.zsh
	@zsh -c 'exit 0' || { echo "Zsh unavailable, cannot test if scripts compile (nested.zsh)"; exit 1; }
	@zsh -c 'zcompile "zsdoc/data/bodies/nested.zsh" 2>/dev/null || echo "Error compiling script body"'
	@zsh -c 'zcompile "zsdoc/data/functions/nested.zsh/dummy" 2>/dev/null || echo "Error compiling function: dummy"'
	@zsh -c 'zcompile "zsdoc/data/functions/nested.zsh/test1" 2>/dev/null || echo "Error compiling function: test1"'
	@zsh -c 'zcompile "zsdoc/data/functions/nested.zsh/test2" 2>/dev/null || echo "Error compiling function: test2"'
	@zsh -c 'zcompile "zsdoc/data/functions/nested.zsh/test3" 2>/dev/null || echo "Error compiling function: test3"'
	@zsh -c 'zcompile "zsdoc/data/functions/nested.zsh/test4" 2>/dev/null || echo "Error compiling function: test4"'
	@zsh -c 'zcompile "zsdoc/data/functions/nested.zsh/test5" 2>/dev/null || echo "Error compiling function: test5"'
	@zsh -c 'zcompile "zsdoc/data/functions/nested.zsh/test6" 2>/dev/null || echo "Error compiling function: test6"'
	@find zsdoc/data/functions zsdoc/data/bodies -iname '*.zwc' -exec rm -f \{\} \;
	@$(PRUNE_EMPTY)
	diff -r zsdoc nested
	@echo

.PHONY: real-zsyh
real-zsyh: ../zsd ../zsd-transform ../zsd-detect ../zsd-to-adoc real-zsyh.zsh
	@echo "=== Testing: real-zsyh.zsh ==="
	rm -rf zsdoc
	../zsd -q real-zsyh.zsh
	@zsh -c 'exit 0' || { echo "Zsh unavailable, cannot test if scripts compile (real-zsyh.zsh)"; exit 1; }
	@zsh -c 'zcompile "zsdoc/data/bodies/real-zsyh.zsh" 2>/dev/null || echo "Error compiling script body"'
	@zsh -c 'zcompile "zsdoc/data/functions/real-zsyh.zsh/_zsh_highlight" 2>/dev/null || echo "Error compiling function: _zsh_highlight"'
	@zsh -c 'zcompile "zsdoc/data/functions/real-zsyh.zsh/_zsh_highlight_add_highlight" 2>/dev/null || echo "Error compiling function: _zsh_highlight_add_highlight"'
	@zsh -c 'zcompile "zsdoc/data/functions/real-zsyh.zsh/_zsh_highlight_apply_zle_highlight" 2>/dev/null || echo "Error compiling function: _zsh_highlight_apply_zle_highlight"'
	@zsh -c 'zcompile "zsdoc/data/functions/real-zsyh.zsh/_zsh_highlight_bind_widgets" 2>/dev/null || echo "Error compiling function: _zsh_highlight_bind_widgets"'
	@zsh -c 'zcompile "zsdoc/data/functions/real-zsyh.zsh/_zsh_highlight_buffer_modified" 2>/dev/null || echo "Error compiling function: _zsh_highlight_buffer_modified"'
	@zsh -c 'zcompile "zsdoc/data/functions/real-zsyh.zsh/_zsh_highlight_call_widget" 2>/dev/null || echo "Error compiling function: _zsh_highlight_call_widget"'
	@zsh -c 'zcompile "zsdoc/data/functions/real-zsyh.zsh/_zsh_highlight_cursor_moved" 2>/dev/null || echo "Error compiling function: _zsh_highlight_cursor_moved"'
	@zsh -c 'zcompile "zsdoc/data/functions/real-zsyh.zsh/_zsh_highlight_load_highlighters" 2>/dev/null || echo "Error compiling function: _zsh_highlight_load_highlighters"'
	@zsh -c 'zcompile "zsdoc/data/functions/real-zsyh.zsh/_zsh_highlight_preexec_hook" 2>/dev/null || echo "Error compiling function: _zsh_highlight_preexec_hook"'
	@find zsdoc/data/functions zsdoc/data/bodies -iname '*.zwc' -exec rm -f \{\} \;
	@$(PRUNE_EMPTY)
	diff -r zsdoc real-zsyh
	@echo

.PHONY: cross-calls
cross-calls: ../zsd ../zsd-transform ../zsd-detect ../zsd-to-adoc cross-calls1.zsh cross-calls2.zsh
	@echo "=== Testing: cross-calls1.zsh, cross-calls2.zsh ==="
	rm -rf zsdoc
	../zsd -q cross-calls1.zsh cross-calls2.zsh
	@zsh -c 'exit 0' || { echo "Zsh unavailable, cannot test if scripts compile (cross-calls*.zsh)"; exit 1; }
	@zsh -c 'zcompile "zsdoc/data/bodies/cross-calls1.zsh" 2>/dev/null || echo "Error compiling 1st script body"'
	@zsh -c 'zcompile "zsdoc/data/bodies/cross-calls2.zsh" 2>/dev/null || echo "Error compiling 2nd script body"'
	@zsh -c 'zcompile "zsdoc/data/functions/cross-calls1.zsh/myfun1" 2>/dev/null || echo "Error compiling function: cross-calls1.zsh/myfun1"'
	@zsh -c 'zcompile "zsdoc/data/functions/cross-calls1.zsh/myfun2" 2>/dev/null || echo "Error compiling function: cross-calls1.zsh/myfun2"'
	@zsh -c 'zcompile "zsdoc/data/functions/cross-calls2.zsh/myfun1" 2>/dev/null || echo "Error compiling function: cross-calls2.zsh/myfun1"'
	@zsh -c 'zcompile "zsdoc/data/functions/cross-calls2.zsh/myfun3" 2>/dev/null || echo "Error compiling function: cross-calls2.zsh/myfun3"'
	@find zsdoc/data/functions zsdoc/data/bodies -iname '*.zwc' -exec rm -f \{\} \;
	@$(PRUNE_EMPTY)
	diff -r zsdoc cross-calls
	@echo

.PHONY: clean
clean:
	rm -rf zsdoc
