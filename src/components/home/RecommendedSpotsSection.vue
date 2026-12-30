<script setup lang="ts">
import { ref, onMounted } from "vue";
import { MapPin, ChevronLeft, ChevronRight } from "lucide-vue-next";
import type { Place } from "@/types/place";
import PlaceCard from "@/components/common/PlaceCard.vue";
import { getPlaces } from "@/api/places";

const props = defineProps<{
  likedSpots: string[];
}>();

const emit = defineEmits<{
  openSpotModal: [id: string];
  toggleLike: [id: string];
}>();

const CATEGORY_TABS = [
  { key: "", label: "전체" },
  { key: "TOUR", label: "관광" },
  { key: "FOOD", label: "음식" },
  { key: "CULTURE", label: "문화" },
  { key: "SHOPPING", label: "쇼핑" },
];

const spots = ref<Place[]>([]);
const loading = ref(false);
const loadError = ref(false);
// 탭을 빠르게 바꾸면 응답 순서가 뒤바뀔 수 있어, 마지막 요청의 결과만 반영한다.
let latestRequestId = 0;
const activeCategory = ref("");

const scrollContainer = ref<HTMLDivElement | null>(null);
const isAtStart = ref(true);
const isAtEnd = ref(false);

const scroll = (direction: "left" | "right") => {
  const container = scrollContainer.value;
  if (!container) return;
  const scrollAmount = 256;
  const targetLeft =
    container.scrollLeft +
    (direction === "left" ? -scrollAmount : scrollAmount);
  container.scrollTo({ left: targetLeft, behavior: "smooth" });
};

const checkScrollPosition = () => {
  const container = scrollContainer.value;
  if (!container) return;
  isAtStart.value = container.scrollLeft <= 5;
  isAtEnd.value =
    container.scrollLeft + container.clientWidth >= container.scrollWidth - 5;
};

async function fetchSpots(category?: string) {
  const requestId = ++latestRequestId;
  loading.value = true;
  loadError.value = false;
  try {
    const result = await getPlaces(category || undefined);
    if (requestId === latestRequestId) spots.value = result.content;
  } catch (e) {
    console.error("관광지 목록 로딩 실패:", e);
    if (requestId === latestRequestId) loadError.value = true;
  } finally {
    if (requestId === latestRequestId) {
      loading.value = false;
      setTimeout(checkScrollPosition, 100);
    }
  }
}

async function selectCategory(key: string) {
  activeCategory.value = key;
  await fetchSpots(key);
}

onMounted(() => fetchSpots());
</script>

<template>
  <section class="recommended-spots">
    <div class="recommended-spots__header flex items-end justify-between mb-4">
      <div class="space-y-2">
        <div
          class="inline-flex items-center gap-2 px-4 py-1.5 rounded-full text-sm"
          style="background: #e8f8f5; color: #3db89e; font-weight: 600"
        >
          <MapPin :size="13" />대전 인기 명소
        </div>
        <h2
          :style="{
            fontWeight: 700,
            fontSize: 'clamp(1.4rem, 2.5vw, 2rem)',
            color: '#1a2e2b',
            letterSpacing: '-0.02em',
          }"
        >
          환승 시간에 딱 맞는 코스
        </h2>
      </div>
      <router-link
        to="/place"
        class="flex items-center gap-1 text-sm hover:gap-2 transition-all duration-200"
        style="color: #3db89e; font-weight: 600; text-decoration: none"
      >
        전체 보기 <ChevronRight :size="16" />
      </router-link>
    </div>

    <!-- 카테고리 탭 -->
    <div class="flex gap-2 mb-6 overflow-x-auto pb-1 scrollbar-none">
      <button
        v-for="tab in CATEGORY_TABS"
        :key="tab.key"
        @click="selectCategory(tab.key)"
        class="px-4 py-1.5 rounded-full text-xs font-bold whitespace-nowrap transition-all"
        :style="
          activeCategory === tab.key
            ? 'background: #3db89e; color: #ffffff;'
            : 'background: #ffffff; color: #6b8c87; border: 1px solid #e2e8f0;'
        "
      >
        {{ tab.label }}
      </button>
    </div>

    <!-- 로딩 -->
    <div v-if="loading" class="flex justify-center items-center h-48">
      <div
        class="w-8 h-8 rounded-full border-2 border-teal-300 border-t-teal-600 animate-spin"
      />
    </div>

    <!-- 불러오기 실패 -->
    <div
      v-else-if="loadError"
      role="alert"
      class="flex flex-col justify-center items-center h-48 gap-4"
    >
      <p class="text-sm text-gray-500 font-medium">
        관광지 정보를 불러오지 못했습니다.
      </p>
      <button
        type="button"
        @click="fetchSpots(activeCategory)"
        class="px-4 py-2 rounded-full text-xs font-bold transition-all"
        style="background: #3db89e; color: #ffffff"
      >
        다시 시도
      </button>
    </div>

    <!-- 카드 슬라이더 -->
    <div v-else class="recommended-spots__carousel relative px-16">
      <button
        @click="scroll('left')"
        type="button"
        class="absolute left-0 top-1/2 -translate-y-1/2 z-40 w-12 h-12 bg-transparent flex items-center justify-center text-[#3db89e] hover:scale-125 transition-all duration-200 disabled:opacity-20 disabled:pointer-events-none cursor-pointer"
        :disabled="isAtStart"
      >
        <ChevronLeft :size="36" :stroke-width="3" />
      </button>

      <div
        ref="scrollContainer"
        @scroll="checkScrollPosition"
        class="spots-scroll-container scroll-smooth"
      >
        <div class="spots-scroll-inner">
          <PlaceCard
            v-for="spot in spots"
            :key="spot.id"
            :spot="spot"
            :liked="likedSpots.includes(spot.id)"
            @click="emit('openSpotModal', spot.id)"
            @toggleLike="emit('toggleLike', spot.id)"
          />
        </div>
      </div>

      <button
        @click="scroll('right')"
        type="button"
        class="absolute right-0 top-1/2 -translate-y-1/2 z-40 w-12 h-12 bg-transparent flex items-center justify-center text-[#3db89e] hover:scale-125 transition-all duration-200 disabled:opacity-20 disabled:pointer-events-none cursor-pointer"
        :disabled="isAtEnd"
      >
        <ChevronRight :size="36" :stroke-width="3" />
      </button>
    </div>
  </section>
</template>

<style scoped>
.spots-scroll-container {
  max-width: 100%;
  min-width: 0;
  overflow-x: auto;
  -webkit-overflow-scrolling: touch;
  padding: 12px 0;
  -ms-overflow-style: none !important;
  scrollbar-width: none !important;
}
.spots-scroll-container::-webkit-scrollbar {
  display: none !important;
  width: 0 !important;
  height: 0 !important;
  background: transparent !important;
}
.spots-scroll-inner {
  display: flex;
  gap: 16px;
  width: max-content;
}

.spots-scroll-inner :deep(.spot-card) {
  width: 228px;
  flex: 0 0 228px;
}
.scroll-smooth {
  scroll-behavior: smooth;
}
.scrollbar-none::-webkit-scrollbar {
  display: none;
}
.scrollbar-none {
  -ms-overflow-style: none;
  scrollbar-width: none;
}

.recommended-spots {
  width: min(100%, 1440px);
  margin: 0 auto;
  overflow: hidden;
  padding: 1.5rem 2rem 4rem;
}

.recommended-spots__carousel {
  min-width: 0;
  overflow: hidden;
}

@media (max-width: 1024px) {
  .recommended-spots {
    padding: 1.25rem 1.5rem 3.5rem;
  }

  .recommended-spots__carousel {
    padding-right: 3.5rem;
    padding-left: 3.5rem;
  }
}

@media (min-width: 768px) and (max-width: 1024px) {
  .recommended-spots {
    padding: 1.25rem 1.75rem 3rem;
  }

  .recommended-spots__carousel {
    padding-right: 2.25rem;
    padding-left: 2.25rem;
  }

  .recommended-spots__carousel > button {
    width: 2.5rem;
    height: 2.5rem;
  }
}

@media (max-width: 767px) {
  .recommended-spots {
    padding: 1rem 1rem 3rem;
  }

  .recommended-spots__header {
    align-items: flex-start;
    gap: 14px;
  }

  .recommended-spots__carousel {
    padding-right: 0;
    padding-left: 0;
  }

  .recommended-spots__carousel > button {
    display: none;
  }
}

@media (max-width: 420px) {
  .recommended-spots {
    padding: 0.75rem 0.75rem 2.5rem;
  }

  .spots-scroll-inner :deep(.spot-card) {
    width: 204px;
    flex-basis: 204px;
  }
}
</style>
