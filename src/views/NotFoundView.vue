<script setup lang="ts">
import { ArrowLeft, Home, MapPin } from 'lucide-vue-next'
import { useRouter } from 'vue-router'

const router = useRouter()

function goBack() {
  if (window.history.length > 1) {
    router.back()
    return
  }

  router.push('/')
}
</script>

<template>
  <section class="not-found-page" aria-labelledby="not-found-title">
    <div class="not-found-page__glow not-found-page__glow--top" aria-hidden="true"></div>
    <div class="not-found-page__glow not-found-page__glow--bottom" aria-hidden="true"></div>

    <div class="not-found-card">
      <div class="not-found-card__icon" aria-hidden="true">
        <MapPin :size="30" stroke-width="2.4" />
      </div>

      <p class="not-found-card__eyebrow">LAYOVER 404</p>
      <h1 id="not-found-title">앗, 이 페이지는 찾을 수 없어요.</h1>
      <p class="not-found-card__description">
        주소가 잘못 입력되었거나 페이지가 이동했어요.<br />
        대전 여행을 계속하려면 홈으로 돌아가 주세요.
      </p>

      <div class="not-found-card__actions">
        <button type="button" class="not-found-card__button not-found-card__button--secondary" @click="goBack">
          <ArrowLeft :size="17" />
          이전 페이지
        </button>
        <button type="button" class="not-found-card__button not-found-card__button--primary" @click="router.push('/')">
          <Home :size="17" />
          홈으로 이동
        </button>
      </div>
    </div>
  </section>
</template>

<style scoped>
.not-found-page {
  position: relative;
  display: grid;
  place-items: center;
  min-height: min(680px, calc(100dvh - 88px));
  overflow: hidden;
  padding: 48px 20px 72px;
  background:
    radial-gradient(circle at 50% 38%, rgba(255, 255, 255, 0.96), rgba(255, 255, 255, 0) 32%),
    linear-gradient(145deg, #f3fbf9 0%, #eef9f6 50%, #fff8ee 100%);
}

.not-found-page__glow {
  position: absolute;
  width: 280px;
  height: 280px;
  border-radius: 999px;
  opacity: 0.7;
  filter: blur(2px);
}

.not-found-page__glow--top {
  top: -130px;
  right: -80px;
  background: rgba(255, 196, 112, 0.32);
}

.not-found-page__glow--bottom {
  bottom: -150px;
  left: -100px;
  background: rgba(89, 190, 171, 0.22);
}

.not-found-card {
  position: relative;
  z-index: 1;
  width: min(100%, 640px);
  padding: 54px 32px 48px;
  border: 1px solid rgba(76, 148, 132, 0.15);
  border-radius: 32px;
  background: rgba(255, 255, 255, 0.82);
  box-shadow: 0 24px 70px rgba(51, 111, 99, 0.13);
  text-align: center;
  backdrop-filter: blur(10px);
}

.not-found-card__icon {
  display: grid;
  place-items: center;
  width: 64px;
  height: 64px;
  margin: 0 auto 20px;
  border-radius: 22px;
  color: #299784;
  background: #e2f6f0;
  transform: rotate(-8deg);
}

.not-found-card__eyebrow {
  margin: 0 0 10px;
  color: #299784;
  font-size: 0.78rem;
  font-weight: 900;
  letter-spacing: 0.16em;
}

.not-found-card h1 {
  margin: 0;
  color: #203b36;
  font-size: clamp(1.5rem, 4vw, 2.15rem);
  font-weight: 900;
  letter-spacing: -0.055em;
  line-height: 1.3;
}

.not-found-card__description {
  margin: 16px 0 30px;
  color: #6c817c;
  font-size: 0.96rem;
  font-weight: 600;
  line-height: 1.75;
}

.not-found-card__actions {
  display: flex;
  justify-content: center;
  gap: 10px;
  flex-wrap: wrap;
}

.not-found-card__button {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  gap: 7px;
  min-width: 142px;
  padding: 12px 18px;
  border: 0;
  border-radius: 14px;
  font: inherit;
  font-size: 0.88rem;
  font-weight: 800;
  cursor: pointer;
  transition: transform 160ms ease, box-shadow 160ms ease, background 160ms ease;
}

.not-found-card__button:hover {
  transform: translateY(-2px);
}

.not-found-card__button--primary {
  color: #fff;
  background: #299784;
  box-shadow: 0 10px 20px rgba(41, 151, 132, 0.2);
}

.not-found-card__button--primary:hover {
  background: #218573;
}

.not-found-card__button--secondary {
  color: #48736b;
  background: #edf7f4;
}

.not-found-card__button--secondary:hover {
  background: #e0f1ec;
}

@media (max-width: 520px) {
  .not-found-page {
    min-height: calc(100dvh - 72px);
    padding: 32px 16px 52px;
  }

  .not-found-card {
    padding: 42px 20px 34px;
    border-radius: 26px;
  }

  .not-found-card__actions {
    flex-direction: column-reverse;
  }

  .not-found-card__button {
    width: 100%;
  }
}
</style>
