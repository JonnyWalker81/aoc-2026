use std::fmt::{self, Display};

use aoc_2026::run;

const DAY: u32 = 2;

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
enum Color {
    Red = 0,
    Orange = 1,
    Yellow = 2,
    Green = 3,
    Blue = 4,
    Violet = 5,
}

impl Display for Color {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        let color_str = match self {
            Color::Red => "Red",
            Color::Orange => "Orange",
            Color::Yellow => "Yellow",
            Color::Green => "Green",
            Color::Blue => "Blue",
            Color::Violet => "Violet",
        };
        write!(f, "{}", color_str)
    }
}

impl From<char> for Color {
    fn from(c: char) -> Self {
        match c {
            'R' | 'r' => Color::Red,
            'O' | 'o' => Color::Orange,
            'Y' | 'y' => Color::Yellow,
            'G' | 'g' => Color::Green,
            'B' | 'b' => Color::Blue,
            'V' | 'v' => Color::Violet,
            _ => panic!("Invalid color character: {}", c),
        }
    }
}

fn part1(input: &str) -> impl std::fmt::Display {
    let input = input.trim();
    // let input = "vbgyor".trim();

    let mut current = Color::Red;
    let mut sum = 0;
    for c in input.chars() {
        let target: Color = c.into();
        // println!("Color: {}, Value: {}", target, target as u32);
        let mut next = (target as i32 - current as i32).rem_euclid(6);
        if target == current {
            next = 6;
        }
        // println!("Current: {}, Target: {}, Next: {}", current, target, next);
        sum += next;
        current = target;
    }

    format!("{}", sum)
}

fn part2(input: &str) -> impl std::fmt::Display {
    // let input = input.trim();
    // let input = "rybryb".trim();

    let preference_offsets = [0, 5, 4, 3, 2, 1];
    let mut counts = [0, 0, 0, 0, 0, 0];

    for c in input.chars() {
        let color: Color = c.into();
        counts[color as usize] += 1;
    }

    let mut remaining = counts.iter().sum::<i32>();
    let mut current = 0;
    let mut total = 0;

    loop {
        let target = pick_best(&preference_offsets, current, &counts);
        total += distance(current, target.unwrap_or(current));
        counts[target.unwrap_or(current) as usize] -= 1;
        current = target.unwrap_or(current);
        remaining -= 1;

        if remaining == 0 {
            break;
        }
    }

    format!("{}", total)
}

fn pick_best(prefs: &[i32], current: i32, counts: &[i32]) -> Option<i32> {
    for offset in prefs {
        let target = (current + offset).rem_euclid(6);
        if counts[target as usize] > 0 {
            return Some(target);
        }
    }

    None
}

fn distance(current: i32, target: i32) -> i32 {
    if current == target {
        return 6;
    }

    (target - current).rem_euclid(6)
}

fn main() {
    run(DAY, part1, part2);
}
