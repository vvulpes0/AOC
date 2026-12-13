let value = function
  | 'o' -> 1
  | 'y' -> 2
  | 'g' -> 3
  | 'b' -> 4
  | 'v' -> 5
  | 'r' -> 6
  | _   -> -1

let go (position, current) next_character =
  let next = value next_character in
  let delta = next - current in
  let new_position = position + delta + if delta <= 0 then 6 else 0 in
  (new_position, next)

let comparing f x y = compare (f x) (f y)

let input =
  stdin
  |> In_channel.input_lines
  |> String.concat ""
  |> String.to_seq

let partA = input |> Seq.fold_left go (0, 6)
let partB =
  let rec bounded_min bound current seq = match seq () with
    | Seq.Nil -> current
    | Seq.Cons (x, rest) ->
      if x = bound then
        x
      else
        (bounded_min[@tail_call]) bound (min x current) rest
  in
  let min_seen_value = input |> Seq.map value |> bounded_min 1 6 in
  let length = input |> Seq.length in
  6*length - (6 - min_seen_value)

(* Explanation for partB:
The furthest any given step can take you is a distance of six.
This happens when the colours are the same.
If the colours differ, you will go less than six by the difference:

  | 1 2 3 4 5 6 |
  | o y g b v r |

As you begin at r,
if everything is r
then the total distance is 6*n
where n is the program length.
But if there are other characters,
the downsteps will occur.
Interveners are irrelevant:
if o is present, then a loss of 5 will happen,
be that directly from r to o
or through some chain like r to v to b to g to y to o.
If o is not present, then a smaller loss will happen,
as the drop chain will be shorter.
*)

let () =
  print_int @@ fst partA;
  print_string "\t";
  print_int partB;
  print_endline ""
