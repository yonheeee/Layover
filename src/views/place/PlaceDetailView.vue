<script setup lang="ts">
import { ref, watch, onMounted, onUnmounted, computed } from "vue";
import { useRouter, useRoute } from "vue-router";
import { ArrowLeft, Search, SlidersHorizontal } from "lucide-vue-next";
import PlaceDetailModal from "@/components/place/PlaceDetailModal.vue";
import PlaceCard from "@/components/common/PlaceCard.vue";
import { getPlaces } from "@/api/places";
import type { PlacePage } from "@/api/places";
import type { Place } from "@/types/place";
import { useBookmarkStore } from "@/stores/bookmark";

const router = useRouter();
const route = useRoute();
const bookmarkStore = useBookmarkStore();

const recommendedPlaces = ref<Place[]>([]);

const currentSlide = ref(0);
let slideTimer: any = null;

const startSlideShow = () => {
  if (slideTimer || recommendedPlaces.value.length <= 1) return;
  slideTimer = setInterval(() => {
    currentSlide.value =
      (currentSlide.value + 1) % recommendedPlaces.value.length;
  }, 4000);
};

async function fetchRecommendedPlaces() {
  try {
    const result = await getPlaces(undefined, undefined, undefined, 0);
    recommendedPlaces.value = result.content
      .filter((place) => place.image)
      .slice(0, 3);
    currentSlide.value = 0;
    startSlideShow();
  } catch (e) {
    console.error("추천 장소 배너 로딩 실패:", e);
    recommendedPlaces.value = [];
  }
}

const CATEGORY_TABS = [
  { key: "", label: "전체" },
  { key: "TOUR", label: "관광명소" },
  { key: "FOOD", label: "음식" },
  { key: "CULTURE", label: "문화/예술" },
  { key: "FESTIVAL", label: "축제/행사" },
  { key: "LEPORTS", label: "레포츠" },
  { key: "SHOPPING", label: "쇼핑" },
  { key: "STAY", label: "숙박" },
];

const activeCategory = ref("");
const searchQuery = ref("");
const selectedDistrict = ref("");
const showDistrictDropdown = ref(false);

const DISTRICT_OPTIONS = ["전체", "동구", "중구", "서구", "유성구", "대덕구"];

function selectDistrict(district: string) {
  selectedDistrict.value = district === "전체" ? "" : district;
  fetchPlaces(0);
}

function handleOutsideClick(e: MouseEvent) {
  const target = e.target as HTMLElement;
  if (!target.closest(".district-filter-container")) {
    showDistrictDropdown.value = false;
  }
}

const places = ref<PlacePage>({
  content: [],
  totalElements: 0,
  totalPages: 0,
  currentPage: 0,
  size: 30,
  hasNext: false,
});
const loading = ref(false);
const loadError = ref(false);
let requestedPage = 0;
// 조건을 빠르게 바꾸면 응답 순서가 뒤바뀔 수 있어, 마지막 요청의 결과만 반영한다.
let latestRequestId = 0;
let debounceTimer: any = null;

async function fetchPlaces(page = 0) {
  const requestId = ++latestRequestId;
  requestedPage = page;
  loading.value = true;
  loadError.value = false;
  try {
    const result = await getPlaces(
      activeCategory.value || undefined,
      searchQuery.value || undefined,
      selectedDistrict.value || undefined,
      page,
    );
    if (requestId === latestRequestId) places.value = result;
  } catch (e) {
    console.error("관광지 목록 로딩 실패:", e);
    if (requestId === latestRequestId) loadError.value = true;
  } finally {
    if (requestId === latestRequestId) loading.value = false;
  }
}

async function selectCategory(key: string) {
  activeCategory.value = key;
  await fetchPlaces(0);
}

watch(searchQuery, () => {
  clearTimeout(debounceTimer);
  debounceTimer = setTimeout(() => fetchPlaces(0), 300);
});

const pageNumbers = computed(() => {
  const total = places.value.totalPages;
  const current = places.value.currentPage;
  let start = Math.max(0, current - 2);
  let end = Math.min(total - 1, current + 2);
  if (end - start < 4) {
    if (start === 0) end = Math.min(4, total - 1);
    else start = Math.max(0, end - 4);
  }
  return Array.from({ length: end - start + 1 }, (_, i) => start + i);
});

const selectedPlaceId = ref<string | null>(null);

function openDetail(place: Place) {
  selectedPlaceId.value = place.id;
}

onMounted(() => {
  fetchRecommendedPlaces();
  fetchPlaces();
  const idFromQuery = route.query.id as string | undefined;
  if (idFromQuery) {
    selectedPlaceId.value = idFromQuery;
  }
  document.addEventListener("click", handleOutsideClick);
});

onUnmounted(() => {
  if (slideTimer) clearInterval(slideTimer);
  clearTimeout(debounceTimer);
  document.removeEventListener("click", handleOutsideClick);
});
</script>

<template>
  <div
    class="place-page"
    style="
      background: linear-gradient(
        155deg,
        #e8f8f5 0%,
        #ffffff 50%,
        #f0faf8 100%
      );
      min-height: calc(100vh - 64px);
    "
  >
    <div class="place-shell max-w-5xl mx-auto px-4 py-6">
      <div class="flex items-center justify-between mb-5">
        <button
          @click="router.back()"
          class="flex items-center gap-2 transition-opacity hover:opacity-70"
          style="color: #6b8c87; font-size: 0.88rem; font-weight: 600"
        >
          <ArrowLeft :size="17" />
        </button>
      </div>

      <!-- 배너 슬라이더 -->
      <section
        v-if="recommendedPlaces.length > 0"
        class="place-hero-slider relative w-full h-[260px] md:h-[320px] rounded-2xl overflow-hidden shadow-sm mb-10 group"
      >
        <div
          v-for="(slide, index) in recommendedPlaces"
          :key="slide.id"
          class="absolute inset-0 transition-opacity duration-1000 ease-in-out"
          :class="currentSlide === index ? 'opacity-100 z-10' : 'opacity-0 z-0'"
        >
          <div
            class="absolute inset-0 bg-gradient-to-t from-black/70 via-black/20 to-transparent z-10"
          ></div>
          <img
            :src="slide.image"
            :alt="slide.name"
            class="w-full h-full object-cover transform scale-100 group-hover:scale-102 transition-transform duration-[4000ms]"
          />
          <div class="absolute bottom-6 left-6 right-6 z-20 text-white">
            <span
              class="px-2.5 py-1 rounded-md bg-teal-500/90 text-[0.68rem] font-bold tracking-wider mb-2 inline-block"
            >
              #{{ slide.category }}
            </span>
            <h2 class="text-xl md:text-2xl font-extrabold tracking-tight mb-1">
              {{ slide.name }}
            </h2>
            <p class="text-xs md:text-sm text-gray-200 font-light opacity-90">
              {{ slide.description || slide.address }}
            </p>
          </div>
        </div>

        <div class="absolute bottom-6 right-6 z-20 flex gap-1.5">
          <button
            v-for="(_, index) in recommendedPlaces"
            :key="index"
            @click="currentSlide = index"
            class="w-2 h-2 rounded-full transition-all"
            :class="currentSlide === index ? 'bg-teal-400 w-5' : 'bg-white/50'"
          ></button>
        </div>
      </section>

      <!-- 결과 수 -->
      <section>
        <div
          class="place-toolbar flex items-center justify-between border-b border-gray-100 pb-3 mb-6"
        >
          <div class="place-toolbar__controls flex items-center gap-2">
            <div class="relative district-filter-container">
              <button
                @click.stop="showDistrictDropdown = !showDistrictDropdown"
                class="flex items-center justify-center transition-all"
              >
                <SlidersHorizontal
                  :size="16"
                  :style="
                    selectedDistrict || activeCategory
                      ? 'color: #3db89e;'
                      : 'color: #6b8c87;'
                  "
                />
              </button>

              <div
                v-if="showDistrictDropdown"
                class="place-filter-menu absolute left-0 top-9 z-50 bg-white rounded-xl shadow-lg border border-gray-100 p-3"
                style="min-width: 280px"
              >
                <!-- 지역 섹션 -->
                <p
                  style="font-size: 0.7rem; color: #6b8c87; font-weight: 600"
                  class="mb-1.5"
                >
                  지역
                </p>
                <div class="flex gap-1.5 overflow-x-auto pb-1 scrollbar-none">
                  <button
                    v-for="district in DISTRICT_OPTIONS"
                    :key="district"
                    @click="selectDistrict(district)"
                    class="px-3 py-1 rounded-full text-xs font-semibold whitespace-nowrap transition-all flex-shrink-0"
                    :style="
                      (district === '전체' && selectedDistrict === '') ||
                      district === selectedDistrict
                        ? 'background: #3db89e; color: #ffffff;'
                        : 'background: #f0faf8; color: #6b8c87;'
                    "
                  >
                    {{ district }}
                  </button>
                </div>

                <!-- 카테고리 섹션 -->
                <p
                  style="font-size: 0.7rem; color: #6b8c87; font-weight: 600"
                  class="mt-3 mb-1.5"
                >
                  카테고리
                </p>
                <div class="flex gap-1.5 overflow-x-auto pb-1 scrollbar-none">
                  <button
                    v-for="tab in CATEGORY_TABS"
                    :key="tab.key"
                    @click="selectCategory(tab.key)"
                    class="px-3 py-1 rounded-full text-xs font-semibold whitespace-nowrap transition-all flex-shrink-0"
                    :style="
                      activeCategory === tab.key
                        ? 'background: #3db89e; color: #ffffff;'
                        : 'background: #f0faf8; color: #6b8c87;'
                    "
                  >
                    {{ tab.label }}
                  </button>
                </div>
              </div>
            </div>

            <div class="place-search relative w-64">
              <input
                v-model="searchQuery"
                type="text"
                placeholder="어디로 떠나고 싶으신가요?"
                class="w-full pl-9 pr-4 py-1.5 rounded-full border border-teal-100 text-xs outline-none bg-white/80 focus:bg-white focus:border-teal-400 transition-all text-[#1a2e2b]"
              />
              <Search class="absolute left-3 top-2 text-teal-500" :size="14" />
            </div>
          </div>
          <span v-if="!loadError" class="text-xs text-gray-400 font-semibold">
            총 <span class="text-teal-600">{{ places.totalElements }}</span
            >개의 장소
          </span>
        </div>

        <!-- 로딩 -->
        <div v-if="loading" class="flex justify-center items-center h-48">
          <div
            class="w-8 h-8 rounded-full border-2 border-teal-300 border-t-teal-600 animate-spin"
          />
        </div>

        <!-- 불러오기 실패: 검색 결과가 없는 것과 구분한다 -->
        <div
          v-else-if="loadError"
          role="alert"
          class="w-full text-center py-20 bg-white rounded-2xl border border-dashed border-gray-200"
        >
          <p class="text-sm text-gray-500 font-medium">
            관광지 정보를 불러오지 못했습니다.
          </p>
          <button
            type="button"
            @click="fetchPlaces(requestedPage)"
            class="mt-4 px-4 py-2 rounded-full text-xs font-bold transition-all"
            style="background: #3db89e; color: #ffffff"
          >
            다시 시도
          </button>
        </div>

        <!-- 카드 그리드 -->
        <div
          v-else-if="places.content.length > 0"
          class="place-card-grid grid grid-cols-1 sm:grid-cols-2 md:grid-cols-4 gap-6 justify-items-center"
        >
          <PlaceCard
            v-for="place in places.content"
            :key="place.id"
            :spot="place"
            :liked="bookmarkStore.bookmarked.has(place.id)"
            @click="openDetail(place)"
            @toggle-like="bookmarkStore.toggleBookmark(place.id)"
          />
        </div>

        <div
          v-else
          class="w-full text-center py-20 bg-white rounded-2xl border border-dashed border-gray-200"
        >
          <p class="text-sm text-gray-400 font-medium">
            해당 카테고리나 조건에 맞는 관광지가 없습니다.
          </p>
        </div>

        <!-- 페이지네이션 -->
        <div
          v-if="!loadError && places.totalPages > 1"
          class="flex items-center justify-center gap-2 mt-10"
        >
          <button
            @click="fetchPlaces(places.currentPage - 1)"
            :disabled="places.currentPage === 0"
            class="px-2 py-1 text-xs font-bold transition-all"
            :style="
              places.currentPage === 0
                ? 'color: #b0c4c1; cursor: not-allowed;'
                : 'color: #3db89e;'
            "
          >
            &lt;
          </button>

          <button
            v-for="n in pageNumbers"
            :key="n"
            @click="fetchPlaces(n)"
            class="px-2 py-1 text-xs font-bold transition-all"
            :style="
              places.currentPage === n
                ? 'color: #3db89e; font-weight: 900;'
                : 'color: #6b8c87;'
            "
          >
            {{ n + 1 }}
          </button>

          <button
            @click="fetchPlaces(places.currentPage + 1)"
            :disabled="!places.hasNext"
            class="px-2 py-1 text-xs font-bold transition-all"
            :style="
              !places.hasNext
                ? 'color: #b0c4c1; cursor: not-allowed;'
                : 'color: #3db89e;'
            "
          >
            &gt;
          </button>
        </div>
      </section>
    </div>

    <PlaceDetailModal :place-id="selectedPlaceId" @close="selectedPlaceId = null" />
  </div>
</template>

<style scoped>
.scrollbar-none::-webkit-scrollbar {
  display: none;
}
.scrollbar-none {
  -ms-overflow-style: none;
  scrollbar-width: none;
}
</style>
