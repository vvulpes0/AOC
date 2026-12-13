TARGETS  = Day01 Day02 Day03 Day04 Day05 Day06
TARGETS += Day07 Day08 Day09 Day10 Day11 Day12
TARGETS += Day09b

.SUFFIXES :
.SUFFIXES : .ml .cmi .cmx
.ml :
	ocamlopt -O3 -o $@ $^ && strip -x -S $@
.ml.cmi :
	ocamlopt -O3 -c -o $* $^
.ml.cmx :
	ocamlopt -O3 -c -o $* $^

.PHONY : all
all : $(TARGETS)

.PHONY : clean
clean :
	rm -f *.o *.cmi *.cmx

.PHONY : distclean
distclean :
	make clean
	rm -f $(TARGETS)

Day10 : PrioQ.cmx Day10.ml
	ocamlopt -O3 -o $@ $^ && strip -x -S $@

Day12 : PrioQ.cmx Day12.ml
	ocamlopt -O3 -o $@ $^ && strip -x -S $@
