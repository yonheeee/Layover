# Layover · 대전 레이오버

> KTX 환승 대기 시간을, 대전 여행으로

<p align="center">
  <img src="docs/images/course-map.png" alt="AI 추천 코스와 지도" width="90%">
</p>

대전역 · 서대전역에서 환승을 기다리는 몇 시간 동안 다녀올 수 있는 대전 여행 코스를 추천하는 웹 서비스입니다.
남은 시간, 관심 카테고리, 이동 수단을 고르면 AI가 코스를 짜고, 서버가 그 결과를 시간 예산과 카테고리 규칙으로 검증 · 보정해 **역으로 돌아올 시간까지 지키는 코스**만 보여 줍니다.

- 📌 2026 관광데이터 활용 공모전 출품작 · 2인 팀
- 📅 2026.05 ~ 2026.09
- 🌐 배포: <https://layover-frontend.pages.dev>
- 🙋 **담당: Frontend · Backend · Infra** — AI 코스 검증 규칙과 경로 API, 스탬프 투어 화면, 튜토리얼, 클라우드 배포와 CI/CD

| 저장소 | 내용 |
| --- | --- |
| **Layover** (현재) | Vue 3 프론트엔드 · 프로젝트 소개 |
| [**Layover_Backend**](https://github.com/yonheeee/Layover_Backend) | Spring Boot 백엔드 · 백엔드 상세 설명 |

<br>

## 한눈에 보는 내 역할

| 영역 | 한 일 | 결과 |
| --- | --- | --- |
| **AI 코스 검증** | AI가 고른 장소를 후보 목록으로 걸러내고, 이동 · 체류 시간 예산과 카테고리 규칙으로 검증 · 보정 | AI가 없는 장소를 지어내거나 시간을 넘기는 코스를 걸러냄 |
| **경로 · 교통 API** | Tmap 도보 · 차량 경로(소요 시간, 택시비, 경로 좌표), 대전 버스 정류장 API 연동 | 장소 사이 이동 수단별 시간 · 비용 표시 |
| **스탬프 투어** | 코스를 투어 타임라인으로 바꾸고, 카카오맵 경로 · 카메라 촬영 흐름 구현 | 추천 코스를 실제로 걸으며 스탬프를 모으는 경험 |
| **튜토리얼** | 화면 요소를 강조하며 단계별로 안내하는 가이드 투어 컴포넌트 | 홈 · 코스 · 스탬프 · 커뮤니티 4개 화면에 재사용 |
| **배포 · CI/CD** | 프론트 Cloudflare Pages, 백엔드 Cloud Run 자동 배포, Docker 원클릭 로컬 실행 | `main` 병합 → 운영 반영까지 자동화 |

<br>

## 화면

| 홈 · 맞춤 코스 찾기 | 첫 방문 튜토리얼 |
| --- | --- |
| <img src="docs/images/home.png" alt="홈"> | <img src="docs/images/home-tour.png" alt="튜토리얼"> |

| 관광지 | 스탬프 투어 |
| --- | --- |
| <img src="docs/images/place.png" alt="관광지 목록"> | <img src="docs/images/stamp-tour.png" alt="스탬프 투어"> |

<br>

## 주요 기능

| 기능 | 설명 |
| --- | --- |
| **맞춤 코스 추천** | 출발역 · 열차 시간(또는 직접 입력한 체류 시간), 관심 카테고리, 이동 수단으로 코스 2개 + 플러스 코스 추천 |
| **코스 지도** | 카카오맵에 코스 경로를 그리고, 구간마다 도보 · 버스 · 택시 소요 시간과 택시비 표시 |
| **관광지** | 한국관광공사 TourAPI 기반 대전 관광지 · 음식점 · 축제 검색, 상세 정보, 찜 |
| **스탬프 투어** | 추천 코스를 따라가며 현장에서 위치 인증 → 사진 촬영 → 꿈씨 캐릭터 뽑기 → 엽서 저장 |
| **커뮤니티 · 채팅** | 여행 후기 공유, 실시간 채팅(SSE) |
| **튜토리얼** | 화면별 단계 안내, 언제든 다시 보기 |

<br>

## 기술 스택

| 구분 | 기술 |
| --- | --- |
| Frontend | Vue 3.5, TypeScript, Vite 6, Pinia, Vue Router, Tailwind CSS 4, Axios, Kakao Maps SDK |
| Backend | Java 21, Spring Boot 4.1, MyBatis, Spring Security(JWT), Redis, AWS S3 |
| Database | TiDB Cloud (운영, MySQL 호환), MySQL 8.4 (로컬) |
| External API | 한국관광공사 TourAPI, TAGO 열차 정보, 카카오(로그인 · 지도 · 모빌리티), Tmap 경로, 대전 버스, 기상청 단기예보, OpenAI(gpt-4o-mini) |
| Infra | Cloudflare Pages, Google Cloud Run, Secret Manager, Upstash Redis, GitHub Actions, Docker Compose, nginx |

<br>

## 시스템 구성

```mermaid
flowchart LR
    U["브라우저<br/>Vue 3 · Kakao Maps"]
    CF["Cloudflare Pages<br/>정적 프론트엔드"]
    subgraph GCP["Google Cloud"]
        CR["Cloud Run<br/>Spring Boot"]
        SM["Secret Manager"]
    end
    DB[("TiDB Cloud")]
    RD[("Upstash Redis<br/>TLS")]
    S3[("AWS S3<br/>커뮤니티 이미지")]
    EXT["외부 API<br/>TourAPI · TAGO · 카카오 · Tmap<br/>대전 버스 · 기상청 · OpenAI"]
    GH["GitHub Actions"]

    U -->|"HTTPS"| CF
    U -->|"REST · SSE"| CR
    CR --> DB
    CR --> RD
    CR --> S3
    CR --> EXT
    SM -.->|"DB · Redis · AWS 비밀값"| CR
    GH -->|"wrangler"| CF
    GH -->|"Workload Identity"| CR
```

<br>

## 내 역할 상세

### 1. AI 코스 추천 검증 (백엔드)

LLM은 그럴듯하지만 틀린 답을 낼 수 있어서, **AI 응답을 그대로 쓰지 않고 서버가 검증한 뒤 통과한 코스만 내보내도록** 했습니다.

- **후보 밖 장소 차단** — 프롬프트에 후보 장소 ID 목록을 주고, 응답에서 그 목록에 없는 ID와 중복 ID는 버립니다. AI가 존재하지 않는 장소를 지어내도 코스에 들어가지 않습니다.
- **시간 예산 검증** — 역 → 장소 → … → 역으로 돌아오는 이동 시간(직선거리 × 1.3 도로 보정)과 카테고리별 체류 시간을 합쳐, 쓸 수 있는 시간을 넘으면 탈락시키거나 뒤에서부터 장소를 줄입니다. 사용자가 고정한 장소는 줄이지 않습니다.
- **카테고리 규칙** — 같은 종류 연속 금지, 식사 1회 · 카페 2회까지 같은 규칙으로 동선을 다듬습니다.

결과 화면의 "추천 근거"에 *AI 응답 검증 후 시간/카테고리 규칙 기반 보정*과 예상 소요 · 가능 시간이 그대로 표시됩니다. 자세한 내용은 [백엔드 README](https://github.com/yonheeee/Layover_Backend#1-ai-코스-추천-검증)에 정리했습니다.

### 2. 스탬프 투어 화면

- 추천받은 코스를 투어 타임라인으로 바꾸고, 카카오맵에 방문 순서와 경로를 그렸습니다.
- 현장 사진 촬영을 위한 카메라 열기 · 촬영 · 종료 흐름과 결과 확인 화면을 만들었습니다.

### 3. 가이드 투어(튜토리얼) 컴포넌트

- 안내할 화면 요소를 밝게 강조하고, 사용자가 그 요소를 직접 눌러야 다음 단계로 넘어가는 방식입니다.
- 요소가 화면 밖에 있으면 스크롤해 가운데로 가져오고, 말풍선 위치를 요소 크기 · 위치에 맞게 다시 계산합니다.
- "안내 그만 보기"는 화면별 키(`layover-tour-home-v1` 등)로 저장해, 안내 내용이 바뀌면 버전만 올려 다시 보여 줄 수 있습니다.
- 하나의 컴포넌트를 홈 · 코스 · 스탬프 · 커뮤니티 4개 화면에서 단계 목록만 바꿔 재사용합니다.

### 4. 배포와 CI/CD

| 대상 | 파이프라인 |
| --- | --- |
| 프론트엔드 | GitHub Actions에서 타입 검사 · 빌드 → Cloudflare Pages 배포 → 배포 주소 응답 확인 |
| 백엔드 | GitHub Actions에서 테스트 · 컨테이너 빌드 → Cloud Run 배포 → `/actuator/health` 확인 |

- 프론트 빌드는 API 주소 · 카카오 키 같은 필수 값이 비어 있으면 **배포 전에 실패**합니다. Vite는 값이 비어도 빌드가 성공하고 해당 기능만 죽기 때문입니다.
- 백엔드는 서비스 계정 키 파일 없이 **Workload Identity Federation**으로 GCP에 인증하고, DB · Redis · AWS 비밀값은 Secret Manager에서 주입합니다.
- Docker(nginx)로 프론트를 컨테이너화했습니다. SPA 새로고침 대응과, 실시간 채팅(SSE)이 끊기지 않도록 해당 경로의 프록시 버퍼링을 끄는 설정을 넣었습니다.
- 백엔드 저장소의 `start-layover.cmd` 하나로 프론트 · 백엔드 · MySQL을 로컬에서 함께 띄울 수 있습니다. ([DOCKER.md](https://github.com/yonheeee/Layover_Backend/blob/main/DOCKER.md))

### 5. 그 밖에

- 마이페이지, 찜 목록, 홈 코스 검색 패널 일부, 게이미피케이션(스탬프 · 포인트 · 엽서) 초기 화면을 만들었습니다.
- 운영 문제 해결: TiDB에서 채팅방 목록이 항상 500을 내던 쿼리 수정, 탈퇴한 계정으로 재가입이 막히던 문제 수정 ([백엔드 트러블슈팅](https://github.com/yonheeee/Layover_Backend#트러블슈팅))

<br>

## 로컬 실행

```bash
npm install
cp .env.example .env   # VITE_API_BASE_URL, VITE_KAKAO_JS_KEY 설정
npm run dev
```

백엔드까지 한 번에 띄우려면 [Layover_Backend의 Docker 통합 실행](https://github.com/yonheeee/Layover_Backend/blob/main/DOCKER.md)을 참고하세요.

<br>

## 팀원

| 이름 | GitHub | 역할 |
| --- | --- | --- |
| 윤선민 | [@seonmin-S2](https://github.com/seonmin-S2) | Frontend · Backend |
| **김연희** | [@yonheeee](https://github.com/yonheeee) | **Frontend · Backend · Infra** |
