let nextId = 0
const LEAP_YEAR = 2024

export function daysInMonth(year, month) {
    return new Date(Date.UTC(year, month, 0)).getUTCDate()
}

export function parse(text) {
    return text.split("\n").map(line => line.trim()).filter(line => line !== "").map(line => {
        const [, month, day, words] = /^(\d\d)-(\d\d) (.+)$/.exec(line) ?? []
        const real = month >= 1 && month <= 12 && day >= 1 && day <= daysInMonth(LEAP_YEAR, Number(month))
        return real ? { id: nextId++, month: Number(month), day: Number(day), text: words }
            : { id: nextId++, month: 0, day: 0, text: line }
    })
}

export function serialize(items) {
    const two = number => String(number).padStart(2, "0")
    return items.map(item => (item.month ? `${two(item.month)}-${two(item.day)} ` : "") + item.text + "\n").join("")
}

export function add(items, month, day, text) {
    const words = text.replace(/\s+/g, " ").trim()
    return words === "" ? items : [...items, { id: nextId++, month, day, text: words }]
}

export function remove(items, id) {
    return items.filter(item => item.id !== id)
}

export function putBack(items, item, index) {
    return [...items.slice(0, index), item, ...items.slice(index)]
}

export function daysLeft(item, today) {
    const from = Date.UTC(today.getFullYear(), today.getMonth(), today.getDate())
    const inYear = year => Date.UTC(year, item.month - 1, Math.min(item.day, daysInMonth(year, item.month)))
    const thisYear = inYear(today.getFullYear())
    return Math.round(((thisYear >= from ? thisYear : inYear(today.getFullYear() + 1)) - from) / 86400000)
}

export function upcoming(items, today) {
    return items.map(item => ({ id: item.id, text: item.text, left: item.month ? daysLeft(item, today) : -1 }))
        .sort((a, b) => (a.left < 0) - (b.left < 0) || a.left - b.left)
}
