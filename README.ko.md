<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="./assets/readme/hero-dark.svg">
    <source media="(prefers-color-scheme: light)" srcset="./assets/readme/hero-light.svg">
    <img src="./assets/readme/hero-light.svg" width="100%" alt="volmap-sqlite. 고정된 SQLite 파일이 디스크에 어떻게 배치되는지 보여 주는 읽기 전용 검사 도구">
  </picture>
</p>

<p align="center"><a href="./README.md">English</a> · <strong>한국어</strong></p>

volmap-sqlite는 SQLite 테이블과 인덱스가 실제로 어느 페이지에 저장되는지
보여 줍니다. 페이지마다 역할을 표시하고 B-tree와 overflow 연결을 따라가며
셀 구조를 디코딩합니다. 데이터베이스에는 아무것도 쓰지 않습니다.

## 동작 방식

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="./assets/readme/how-it-works-dark.svg">
    <source media="(prefers-color-scheme: light)" srcset="./assets/readme/how-it-works-light.svg">
    <img src="./assets/readme/how-it-works-light.svg" width="100%" alt="volmap-sqlite 구조. CLI가 InspectionSession을 시작하면 세션이 고정된 SQLite 파일을 읽고 웹 또는 터미널 어댑터가 세션의 검사 그래프를 조회한다">
  </picture>
</p>

`volmap-sqlite` 실행 파일은 고정된 메인 파일 하나와 옆에 있는 `-wal`,
`-journal`, `-shm` 사이드카를 열고 `InspectionSession`을 시작합니다. 세션은
페이지를 스캔해 검사 그래프 하나를 만듭니다. 페이지 증거는 메모리 캐시에
두다가 캐시가 차면 비공개 임시 SQLite 파일로 내려 씁니다. 웹 어댑터는 이
그래프를 HTTP로 내장 브라우저 UI에 제공하고 `--terminal`을 주면 터미널
어댑터가 같은 그래프를 읽습니다.

## 빠른 시작

[`just`](https://github.com/casey/just), SQLite를 지원하는 Python 3,
[고정 빌드 툴체인](release/README.md#pinned-build)을 설치합니다. 툴체인은
Rust, Node.js 25.8.0, npm 11.11.0, C 툴체인입니다.
[mise](https://mise.jdx.dev/)가 있으면 레시피가 `mise.toml`에 고정된 Node.js와
npm을 직접 설치하고, `PATH`의 다른 `npm`보다 먼저 씁니다. 그다음 실행합니다.

```sh
git clone https://github.com/vimkim/volmap-sqlite.git && cd volmap-sqlite
just serve
```

`just serve`는 실행 파일을 빌드하고 데모 데이터베이스를 만든 뒤 catalog
데모를 `0.0.0.0:3000`에서 띄웁니다. 터미널에 찍힌 **Page atlas** URL을 여세요.
바로 다음 줄에 바인드 주소가 나옵니다. 다른 컴퓨터에서 접속하려면 URL의
`127.0.0.1`을 서버 주소로 바꾸면 됩니다.
서버는 Ctrl-C로 멈춥니다.

다른 레시피는 `just --choose` 메뉴에서 고를 수 있습니다.

## 실제 화면

![Page atlas showing the catalog database's color-coded pages and selected-page evidence](docs/screenshots/page-atlas.png)

**Page atlas**는 물리 페이지 지도를 페이지 역할, 바이트 범위, 그 페이지를 쓰는
테이블이나 인덱스와 이어 줍니다.

![Schema flow showing the orders table declaration, root B-tree page, and attributed pages](docs/screenshots/schema-flow.png)

**Schema flow**는 테이블이나 인덱스를 저장된 선언에서 루트 B-tree, 소속 페이지까지
따라갑니다. 두 스크린샷 모두 동봉된 catalog 데모 화면입니다.

같은 순서로 둘러보려면 이렇게 합니다.

1. **Page atlas**에서 페이지를 고르면 역할, 바이트 배치, 셀이 보입니다.
2. **Schema flow**로 바꾸고 **orders**를 골라 저장 경로를 따라갑니다.
3. **documents**, **Root B-tree page**를 차례로 고르고 셀을 선택합니다.
   **Deep-inspect selected cell**을 누르면 레코드를 디코딩하고 overflow 체인을
   따라갑니다. 애플리케이션 값은 이 동작을 직접 실행해야만 보입니다. BLOB은
   타입과 길이만 표시합니다.

## 사용법

### 데모

| Command | 여는 화면 |
| --- | --- |
| `just example web` | 브라우저로 여는 catalog 데모 (`just serve`와 같음) |
| `just example web wal` | WAL 데모. 정상 WAL의 사이드카 보고를 봅니다 |
| `just example web damaged` | 손상 데모. 셀 포인터 하나가 페이지 헤더 안을 가리킵니다 |
| `just example terminal` | 터미널로 여는 catalog 데모. `q`로 나갑니다 |
| `just example guide` | 데모별로 볼 곳을 출력합니다 |

데모마다 자세한 설명은 [예제 가이드](examples/README.md)에 있습니다.

### 내 데이터베이스 열기

```sh
just user web '/path/to/frozen.sqlite'
just user web '/path/to/frozen.sqlite' --listen 127.0.0.1:0
just user terminal '/path/to/frozen.sqlite'
```

경로 뒤의 인자는 실행 파일에 그대로 넘어갑니다. `--listen`을 주면 레시피 기본값
`0.0.0.0:3000` 대신 그 주소를 씁니다. 기본 주소는 `VOLMAP_HOST`와
`VOLMAP_PORT`로 바꿀 수 있고 `just serve-dev2`는 `192.168.4.2`에만 바인딩합니다.

`just` 없이 실행 파일만 써도 됩니다. 이때 기본 주소는 `127.0.0.1:3000`입니다.

```sh
./volmap-sqlite /path/to/frozen.sqlite
./volmap-sqlite /path/to/frozen.sqlite --terminal
```

루프백이 아닌 주소에는 인증도 TLS도 없습니다. 공유 네트워크에서는 포트를 직접
막아 두세요.

### 안정된 입력 고르기

멈춘 데이터베이스나 메인 파일과 사이드카를 함께 복사한 사본을 쓰세요. Volmap은
**메인 파일 이미지**를 검사합니다. WAL과 롤백 저널은 보고만 하고 변경 내용을
적용하지 않으므로 화면의 페이지가 마지막으로 커밋된 상태와 다를 수 있습니다.
변경 감지 기능이 있어도 사용 중인 데이터베이스를 안전하게 검사할 수는 없습니다.

Volmap은 구조 진단만 보고합니다. 데이터베이스를 수정하거나 복구하지 않고 SQL
콘솔도 없습니다.

### 주요 옵션

| Option | 효과 |
| --- | --- |
| `--terminal` | 웹 서버 대신 키보드로 조작하는 터미널 화면을 엽니다 |
| `--listen ADDR` | 웹 서버 주소. 기본값은 `127.0.0.1:3000`입니다 |
| `--semantic-metadata` | 자원 제한을 건 헬퍼 프로세스가 비공개 사본에서 스키마 메타데이터를 읽어 덧붙입니다 |
| `--max-*`, `--page-cache-bytes` | 스캔, 순회, 심층 검사, 웹 응답의 자원 한도 |

`volmap-sqlite --help`가 모든 한도와 기본값을 보여 줍니다.

## 개발

| Command | 실행 내용 |
| --- | --- |
| `just check` | 포맷 검사, Clippy, Rust 테스트, 프런트엔드 타입 검사와 테스트 |
| `just test` | `cargo test --locked --all-targets --all-features` |
| `just lint` | 경고를 오류로 보는 `cargo clippy` |
| `just fmt` | `cargo fmt` |
| `just test-frontend` | 프런트엔드 빌드와 Vitest |
| `just fuzz` | 기본 적대적 입력 퍼즈 프로파일 |
| `just user release` | `target/v1-release`에 고정 릴리스 실행 파일 빌드 |
| `just readme-diagrams` | `assets/readme/source/how-it-works.json`으로 동작 방식 SVG 재생성 |

`just readme-diagrams`에는 Archify 스킬이 필요합니다. 스킬이
`~/.agents/skills/archify`에 없으면 `ARCHIFY`로 경로를 지정하세요.

## 문서

- [상세 사용법과 기술 참고](docs/usage.md): 검사 동작, 한도, API, 검증 명령
- [예제 가이드](examples/README.md): catalog, WAL, 손상 데모
- [릴리스 빌드와 검증](release/README.md): 준비물, 재현 가능한 빌드, 체크섬
- [도메인 용어집](CONTEXT.md): Inspector 전반에서 쓰는 용어

## 라이선스

[Cargo.toml](Cargo.toml)에 선언된 대로 Apache-2.0입니다.
