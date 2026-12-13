module Range =
  struct
    type t = int * int
      let compare (start1, length1) (start2, length2) =
        match Stdlib.compare start1 start2 with
          | 0 -> Stdlib.compare length1 length2
          | c -> c
      let cardinal (_, length) = max length 0
      let empty = (0, 0)
      let singleton start = (start, 1)
      let is_empty r = cardinal r = 0
      let offset delta (start, length) = (start + delta, length)
      let negate (start, length) = (-(start + length - 1), length)
      let restrict_greater_eq n (start, length) =
        if start >= n then (start, length)
        else (n, length - (n - start))
      let restrict_greater n = restrict_greater_eq (n + 1)
      let restrict_less n (start, length) =
        if start + length <= n then (start, length)
        else (start, n - start)
      let restrict_less_eq n = restrict_less (n + 1)
      let merge_all xs =
        let[@tail_mod_cons] rec aux = function
          | [] -> []
          | [x] -> [x]
          | x :: y :: t ->
              if fst x + snd x >= fst y then
                let bound = max (fst x + snd x) (fst y + snd y) in
                (aux[@tail_call]) ((fst x, bound - fst x) :: t)
              else
                x :: (aux[@tail_call]) (y :: t)
        in List.filter (Fun.negate is_empty) xs
           |> List.sort compare
           |> aux
  end

let words = String.split_on_char ' '

let update acc string = match words string with
  | ["acc"; "="; "acc"; "+"; w] -> acc + int_of_string w
  | ["acc"; "="; w; "-"; "acc"] -> int_of_string w - acc
  | ["acc"; "="; "acc"; "+"; w; "if"; "acc"; "<"; y] ->
    if acc < int_of_string y then acc + int_of_string w else acc
  | ["acc"; "="; "acc"; "+"; w; "if"; "acc"; ">"; y] ->
    if acc > int_of_string y then acc + int_of_string w else acc
  | ["acc"; "="; w; "-"; "acc"; "if"; "acc"; "<"; y] ->
    if acc < int_of_string y then int_of_string w - acc else acc
  | ["acc"; "="; w; "-"; "acc"; "if"; "acc"; ">"; y] ->
    if acc > int_of_string y then int_of_string w - acc else acc
  | _ -> acc

let inv_update string accs = match words string with
  | ["acc"; "="; "acc"; "+"; w] ->
    List.map (Range.offset (-int_of_string w)) accs
  | ["acc"; "="; w; "-"; "acc"] ->
    List.map (fun x -> Range.offset (int_of_string w) @@ Range.negate x) accs
  | ["acc"; "="; "acc"; "+"; w; "if"; "acc"; "<"; ys] ->
    let y = int_of_string ys in
    let go acc =
      [ acc |> Range.offset (-int_of_string w) |> Range.restrict_less y
      ; acc |> Range.restrict_greater_eq y
      ] |> List.filter (Fun.negate Range.is_empty)
    in List.concat_map go accs |> Range.merge_all
  | ["acc"; "="; "acc"; "+"; w; "if"; "acc"; ">"; ys] ->
    let y = int_of_string ys in
    let go acc =
      [ acc |> Range.restrict_less_eq y
      ; acc |> Range.offset (-int_of_string w) |> Range.restrict_greater y
      ] |> List.filter (Fun.negate Range.is_empty)
    in List.concat_map go accs |> Range.merge_all
  | ["acc"; "="; w; "-"; "acc"; "if"; "acc"; "<"; ys] ->
    let y = int_of_string ys in
    let go acc =
      [ Range.(negate acc |> offset (int_of_string w) |> restrict_less y)
      ; acc |> Range.restrict_greater_eq y
      ] |> List.filter (Fun.negate Range.is_empty)
    in List.concat_map go accs |> Range.merge_all
  | ["acc"; "="; w; "-"; "acc"; "if"; "acc"; ">"; ys] ->
    let y = int_of_string ys in
    let go acc =
      [ acc |> Range.restrict_less_eq y
      ; Range.(negate acc |> offset (int_of_string w) |> restrict_greater y)
      ] |> List.filter (Fun.negate Range.is_empty)
    in List.concat_map go accs |> Range.merge_all
  | _ -> accs

let input = stdin |> In_channel.input_lines

let part_a = List.fold_left update 2026 input

let part_b =
  List.fold_right inv_update input [Range.singleton 2026]
  |> List.map Range.cardinal
  |> List.fold_left ( + ) 0

let () =
  print_int part_a;
  print_string "\t";
  print_int part_b;
  print_endline ""
