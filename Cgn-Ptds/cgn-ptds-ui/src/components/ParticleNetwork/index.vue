<template>
  <canvas ref="canvasRef" class="particle-network"></canvas>
</template>

<script setup>
/**
 * 粒子连线动画背景
 * 粒子缓慢漂移，距离较近的粒子之间自动连线；鼠标附近的粒子会被轻微推开，并与鼠标位置连线
 */
const props = defineProps({
  // 粒子数量上限（实际数量按屏幕面积计算）
  maxCount: {
    type: Number,
    default: 110
  },
  // 粒子之间连线的最大距离（px）
  linkDistance: {
    type: Number,
    default: 140
  },
  // 鼠标影响的范围（px）
  mouseRadius: {
    type: Number,
    default: 170
  }
})

const canvasRef = ref(null)

let ctx = null
let glowSprite = null
let particles = []
let width = 0
let height = 0
let rafId = 0
let resizeObserver = null
const mouse = { x: -9999, y: -9999 }
// 系统开启"减少动态效果"时只绘制一帧静态画面
const reduceMotion = window.matchMedia('(prefers-reduced-motion: reduce)').matches

// 预先画好一张发光的小图，之后每个粒子直接贴图，比逐个设置阴影快
function createGlowSprite() {
  const size = 64
  const canvas = document.createElement('canvas')
  canvas.width = size
  canvas.height = size
  const c = canvas.getContext('2d')
  const gradient = c.createRadialGradient(size / 2, size / 2, 0, size / 2, size / 2, size / 2)
  gradient.addColorStop(0, 'rgba(56, 189, 248, 0.5)')
  gradient.addColorStop(0.4, 'rgba(56, 189, 248, 0.14)')
  gradient.addColorStop(1, 'rgba(56, 189, 248, 0)')
  c.fillStyle = gradient
  c.fillRect(0, 0, size, size)
  return canvas
}

function createParticle() {
  // 少量粒子更大更亮，其余是小点
  const big = Math.random() < 0.15
  return {
    x: Math.random() * width,
    y: Math.random() * height,
    vx: (Math.random() - 0.5) * 0.4,
    vy: (Math.random() - 0.5) * 0.4,
    r: big ? 2.2 + Math.random() * 1.2 : 0.9 + Math.random() * 0.9,
    big
  }
}

function initParticles() {
  const count = Math.min(props.maxCount, Math.max(30, Math.round((width * height) / 15000)))
  particles = Array.from({ length: count }, createParticle)
}

function resize() {
  const el = canvasRef.value
  if (!el) return
  const rect = el.getBoundingClientRect()
  if (rect.width === 0 || rect.height === 0) return
  const dpr = Math.min(window.devicePixelRatio || 1, 2)
  width = rect.width
  height = rect.height
  el.width = width * dpr
  el.height = height * dpr
  ctx.setTransform(dpr, 0, 0, dpr, 0, 0)
  initParticles()
}

function draw() {
  ctx.clearRect(0, 0, width, height)
  const link = props.linkDistance
  const link2 = link * link
  const radius = props.mouseRadius

  particles.forEach(p => {
    // 鼠标附近的粒子被轻微推开
    const dx = p.x - mouse.x
    const dy = p.y - mouse.y
    const dist = Math.sqrt(dx * dx + dy * dy)
    if (dist < radius && dist > 0.01) {
      const force = ((radius - dist) / radius) * 0.03
      p.vx += (dx / dist) * force
      p.vy += (dy / dist) * force
    }
    // 限制最大速度
    const speed = Math.sqrt(p.vx * p.vx + p.vy * p.vy)
    if (speed > 0.8) {
      p.vx = (p.vx / speed) * 0.8
      p.vy = (p.vy / speed) * 0.8
    }
    p.x += p.vx
    p.y += p.vy
    // 飘出边界后从另一侧进入
    if (p.x < -20) p.x = width + 20
    else if (p.x > width + 20) p.x = -20
    if (p.y < -20) p.y = height + 20
    else if (p.y > height + 20) p.y = -20
  })

  ctx.lineWidth = 1
  for (let i = 0; i < particles.length; i++) {
    const a = particles[i]
    for (let j = i + 1; j < particles.length; j++) {
      const b = particles[j]
      const dx = a.x - b.x
      const dy = a.y - b.y
      const d2 = dx * dx + dy * dy
      if (d2 < link2) {
        ctx.strokeStyle = `rgba(96, 165, 250, ${((1 - Math.sqrt(d2) / link) * 0.38).toFixed(3)})`
        ctx.beginPath()
        ctx.moveTo(a.x, a.y)
        ctx.lineTo(b.x, b.y)
        ctx.stroke()
      }
    }
    // 与鼠标位置连线
    const mdx = a.x - mouse.x
    const mdy = a.y - mouse.y
    const md2 = mdx * mdx + mdy * mdy
    if (md2 < radius * radius) {
      ctx.strokeStyle = `rgba(56, 189, 248, ${((1 - Math.sqrt(md2) / radius) * 0.45).toFixed(3)})`
      ctx.beginPath()
      ctx.moveTo(a.x, a.y)
      ctx.lineTo(mouse.x, mouse.y)
      ctx.stroke()
    }
  }

  particles.forEach(p => {
    const glowSize = p.big ? 24 : 12
    ctx.drawImage(glowSprite, p.x - glowSize / 2, p.y - glowSize / 2, glowSize, glowSize)
    ctx.fillStyle = p.big ? 'rgba(186, 230, 253, 0.95)' : 'rgba(125, 211, 252, 0.85)'
    ctx.beginPath()
    ctx.arc(p.x, p.y, p.r, 0, Math.PI * 2)
    ctx.fill()
  })
}

function step() {
  draw()
  rafId = requestAnimationFrame(step)
}

function onMouseMove(e) {
  const el = canvasRef.value
  if (!el) return
  const point = e.touches ? e.touches[0] : e
  if (!point) return
  const rect = el.getBoundingClientRect()
  mouse.x = point.clientX - rect.left
  mouse.y = point.clientY - rect.top
}

function onMouseLeave(e) {
  // 鼠标离开浏览器窗口时取消连线
  if (!e.relatedTarget) {
    mouse.x = -9999
    mouse.y = -9999
  }
}

onMounted(() => {
  ctx = canvasRef.value.getContext('2d')
  glowSprite = createGlowSprite()
  resize()
  resizeObserver = new ResizeObserver(resize)
  resizeObserver.observe(canvasRef.value)
  window.addEventListener('mousemove', onMouseMove)
  window.addEventListener('touchmove', onMouseMove, { passive: true })
  document.addEventListener('mouseout', onMouseLeave)
  if (reduceMotion) {
    draw()
  } else {
    rafId = requestAnimationFrame(step)
  }
})

onBeforeUnmount(() => {
  cancelAnimationFrame(rafId)
  if (resizeObserver) resizeObserver.disconnect()
  window.removeEventListener('mousemove', onMouseMove)
  window.removeEventListener('touchmove', onMouseMove)
  document.removeEventListener('mouseout', onMouseLeave)
})
</script>

<style lang="scss" scoped>
.particle-network {
  position: absolute;
  inset: 0;
  z-index: 0;
  width: 100%;
  height: 100%;
  pointer-events: none;
}
</style>
