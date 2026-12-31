// A session belongs to one effect only, never to the lifetime of a web view.
window.tbAudio = (() => {
  let active = null
  function stop(session = active) {
    if (!session || session !== active) return
    active = null
    const { ctx, bus, watchdog } = session
    clearTimeout(watchdog)
    const close = () => {
      try { bus?.disconnect() } catch {}
      if (ctx.state !== 'closed') ctx.close().catch(() => {})
    }
    if (!bus || ctx.state !== 'running') return close()
    try {
      const t = ctx.currentTime
      bus.gain.cancelScheduledValues(t)
      bus.gain.setValueAtTime(bus.gain.value, t)
      bus.gain.linearRampToValueAtTime(0, t + 0.025)
      setTimeout(close, 55)
    } catch { close() }
  }
  function play(enabled, schedule) {
    stop()
    if (!enabled || document.hidden) return
    const AC = window.AudioContext || window.webkitAudioContext
    if (!AC) return
    let session
    try {
      const ctx = new AC()
      active = session = { ctx }
      const bus = session.bus = ctx.createGain()
      bus.gain.setValueAtTime(0, ctx.currentTime)
      bus.gain.linearRampToValueAtTime(1, ctx.currentTime + 0.015)
      bus.connect(ctx.destination)
      session.watchdog = setTimeout(() => stop(session), 8000)
      ctx.resume().catch(() => stop(session))
      let pending = 0
      function oscillator() {
        const node = ctx.createOscillator()
        pending++
        node.onended = () => {
          node.disconnect()
          if (--pending === 0) stop(session)
        }
        return node
      }
      schedule(ctx, bus, oscillator)
      if (!pending) stop(session)
    } catch { if (session) stop(session) }
  }
  window.addEventListener('pagehide', () => stop())
  document.addEventListener('visibilitychange', () => { if (document.hidden) stop() })
  return { play, stop: () => stop() }
})()
