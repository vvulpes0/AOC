let[@tail_mod_cons] rec split n string =
  match String.cut_first n string with
    | ("", "") -> []
    | (current, rest) -> current :: (split[@tail_call]) n rest

let sequence seq =
  if seq |> Seq.exists Option.is_none then
    None
  else
    seq |> Seq.map Option.get |> Option.some

let overlay s t =
  let overlay_char x y =
    if x = y || x = '?' then Some y else if y = '?' then Some x else None
  in
  Seq.map2 overlay_char (String.to_seq s) (String.to_seq t)
  |> sequence
  |> Option.map String.of_seq

let is_valid = function
  | [] -> true
  | h :: t ->
    let overlay_opt pattern test = match pattern with
      | None -> None
      | Some p -> overlay p test
    in
    let aux pattern test = test |> overlay_opt pattern in
    t |> List.fold_left aux (Some h) |> Option.is_some

let instruction_count string =
  let rec aux n =
    if split n string |> is_valid then n else (aux[@tail_call]) (n + 1)
  in aux 1

let input = stdin |> In_channel.input_lines

let part_a = input |> List.map instruction_count |> List.fold_left ( + ) 0
let part_b = input |> List.fold_left ( ^ ) "" |> instruction_count

let () =
  print_int part_a;
  print_string "\t";
  print_int part_b;
  print_endline ""
