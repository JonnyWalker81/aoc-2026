use std::fs;
use std::path::PathBuf;
use std::time::Instant;

pub fn input(day: u32) -> String {
    let path = input_path(day);
    fs::read_to_string(&path)
        .unwrap_or_else(|e| panic!("failed to read {}: {e}", path.display()))
}

pub fn input_path(day: u32) -> PathBuf {
    let mut root = PathBuf::from(env!("CARGO_MANIFEST_DIR"));
    root.push("inputs");
    root.push(format!("day{day:02}.txt"));
    root
}

pub fn run<T: std::fmt::Display, U: std::fmt::Display>(
    day: u32,
    part1: impl FnOnce(&str) -> T,
    part2: impl FnOnce(&str) -> U,
) {
    let raw = input(day);
    let input = raw.trim_end_matches('\n');

    let t = Instant::now();
    let p1 = part1(input);
    let d1 = t.elapsed();

    let t = Instant::now();
    let p2 = part2(input);
    let d2 = t.elapsed();

    println!("day {day:02}");
    println!("  part 1: {p1}  ({d1:.2?})");
    println!("  part 2: {p2}  ({d2:.2?})");
}
