module IntMap = Map.Make(Int)

let bump_count m =
  m
  |> Option.fold ~none:1 ~some:(( + ) 1)
  |> Option.some

let counter =
  IntMap.empty
  |> List.fold_left (fun acc n -> acc |> IntMap.update n bump_count)

let insert_min (a, b, c) x =
  if snd x < snd b then
    if snd x < snd a then (x, a, b) else (a, x, b)
  else
    if snd x < snd c then (a, b, x) else (a, b, c)

let insert_max (a, b, c) x =
  if snd x > snd b then
    if snd x > snd c then (b, c, x) else (b, x, c)
  else
    if snd x > snd a then (x, b, c) else (a, b, c)

let rec extremes min3 max3 = function
  | [] -> (min3, max3)
  | x :: rest ->
    rest
    |> extremes (x |> insert_min min3) (x |> insert_max max3)

let products_of_extremes = function
  | x :: y :: z :: rest ->
    let (a, b, c), (d, e, f) = extremes (x,y,z) (x,y,z) rest in
      (fst a * fst b * fst c, fst d * fst e * fst f)
  | _ -> (1, 1)

let partB, partA =
  stdin
  |> In_channel.input_lines
  |> List.map int_of_string
  |> counter
  |> IntMap.bindings
  |> products_of_extremes

let () =
  print_int partA;
  print_string "\t";
  print_int partB;
  print_endline ""
