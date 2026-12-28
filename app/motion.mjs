export const defaultFps = 60

export function readFps(text) {
    const fps = JSON.parse(text)?.fps ?? defaultFps
    if (!Number.isInteger(fps) || fps < 30 || fps > 240) throw new Error("fps must be a whole number from 30 to 240")
    return fps
}

export function outCubic(t) { return 1 - (1 - t) ** 3 }
