#!/usr/bin/env node
import assert from "node:assert/strict"
import { add, daysLeft, parse, serialize, upcoming } from "../app/dates.mjs"

const left = (month, day, today) => daysLeft({ month, day }, new Date(`${today}T23:30:00`))

assert.equal(left(12, 27, "2026-12-27"), 0)
assert.equal(left(12, 28, "2026-12-27"), 1)
assert.equal(left(12, 26, "2026-12-27"), 364)
assert.equal(left(1, 1, "2026-12-31"), 1)
assert.equal(left(3, 14, "2026-12-27"), 77)
assert.equal(left(12, 26, "2027-12-27"), 365)
assert.equal(left(2, 29, "2027-02-27"), 1)
assert.equal(left(2, 29, "2027-02-28"), 0)
assert.equal(left(2, 29, "2028-02-28"), 1)
assert.equal(left(2, 29, "2027-03-01"), 365)

const file = "03-14 Mom's birthday\n02-29 leap\n13-40 not a day\n04-31 nor this\njust words\n"
const items = parse(file)
const someDay = new Date("2026-12-27T08:00:00")
assert.equal(serialize(items), file)
assert.deepEqual(upcoming(items, someDay).map(item => [item.text, daysLeft(item, someDay)]),
    [["leap", 63], ["Mom's birthday", 77], ["13-40 not a day", -1], ["04-31 nor this", -1], ["just words", -1]])
assert.equal(serialize(add([], 3, 4, "  a\nb ")), "03-04 a b\n")
assert.equal(add(items, 3, 4, "  "), items)
assert.deepEqual(upcoming(parse("03-04 a\n03-04 b\n03-04 c\n"), new Date()).map(item => item.text), ["a", "b", "c"])
console.log("dates: ok")
