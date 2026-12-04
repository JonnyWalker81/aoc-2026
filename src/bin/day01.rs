use std::fmt;

use aoc_2026::run;

const DAY: u32 = 1;

fn part1(input: &str) -> impl std::fmt::Display {
    let lines = input.trim().lines();

    let mut freq = std::collections::HashMap::new();
    for l in lines {
        let num: u64 = l.parse().expect("number");
        // freq.entry(num).and_modify(|n| *n += 1).or_insert(1);
        freq.entry(num).or_insert((num, 0)).1 += 1;
    }

    let mut top_three = freq.values().cloned().collect::<Vec<(u64, i32)>>();

    top_three.sort_by(|a, b| b.1.cmp(&a.1));

    for n in &top_three {
        println!("{}: {}", n.0, n.1);
    }

    let top = top_three
        .iter()
        .take(3)
        .cloned()
        .collect::<Vec<(u64, i32)>>();
    let result = top.iter().map(|n| n.0).product::<u64>();

    fmt::format(format_args!("{}", result))
}

fn part2(input: &str) -> impl std::fmt::Display {
    let lines = input.trim().lines();

    let mut freq = std::collections::HashMap::new();
    for l in lines {
        let num: u64 = l.parse().expect("number");
        // freq.entry(num).and_modify(|n| *n += 1).or_insert(1);
        freq.entry(num).or_insert((num, 0)).1 += 1;
    }

    let mut top_three = freq.values().cloned().collect::<Vec<(u64, i32)>>();

    top_three.sort_by(|a, b| a.1.cmp(&b.1));

    for n in &top_three {
        println!("{}: {}", n.0, n.1);
    }

    let top = top_three
        .iter()
        .take(3)
        .cloned()
        .collect::<Vec<(u64, i32)>>();
    let result = top.iter().map(|n| n.0).product::<u64>();

    fmt::format(format_args!("{}", result))
}

fn main() {
    run(DAY, part1, part2);
}
