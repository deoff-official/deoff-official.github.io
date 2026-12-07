# DEOFF 출고·CS 대시보드

주소: **https://deoff.linked.co.kr**

출고/CS 엑셀을 업로드 담당자(`admin`)가 올리면 저장되고, 로그인한 모든 사람의 화면에 실시간으로 반영됩니다.

- 화면: GitHub Pages (이 저장소) · 데이터·로그인: Supabase
- 로그인: 아이디/비밀번호. `admin` = 업로드 담당, 그 밖의 아이디 = 보기 전용
- 엑셀 원본은 저장하지 않습니다. 대시보드에 필요한 항목만 저장하고, 고객 이름은 가리며, 연락처·주소는 읽지도 저장하지도 않습니다.
- 업로드할 때마다 일자·시간, 파일명, 줄 수, 올린 아이디가 기록됩니다. 데이터는 최근 7일(날짜별 마지막 업로드)치를 보관해 되돌릴 수 있습니다.

## 처음 설정 (한 번만)

### 1. Supabase 프로젝트
1. supabase.com → New project (이름 `deoff-dashboard`, Region: Northeast Asia (Seoul))
2. **SQL Editor** → `supabase/schema.sql` 내용을 전부 붙여넣고 **Run**

### 2. 아이디 만들기
**Authentication → Users → Add user → Create new user**
- 업로드 담당: Email `admin@deoff.local`, Password 직접 입력, **Auto Confirm User 체크** → 로그인 아이디는 `admin`
- 직원 공용: Email `staff@deoff.local`, Password 직접 입력, **Auto Confirm User 체크** → 로그인 아이디는 `staff`
- 직원별로 따로 주고 싶으면 `kim@deoff.local` 처럼 더 만들면 됩니다 (모두 보기 전용).

### 3. 아무나 가입하지 못하게 막기 (중요)
**Authentication → Sign In / Providers** 에서 **Allow new users to sign up** 을 끕니다.
이걸 켜 두면 외부인이 스스로 계정을 만들어 데이터를 볼 수 있습니다.

### 4. 키 넣기
**Project Settings → API** 의 `Project URL`과 `anon public` 키를 `config.js`에 넣습니다.
`service_role` 키는 절대 넣지 마세요.

## 비밀번호 바꾸기 / 직원 퇴사
Authentication → Users 에서 해당 아이디의 비밀번호를 바꾸거나 계정을 삭제합니다.
공용 `staff` 계정을 쓰는 경우, 퇴사자가 생기면 `staff` 비밀번호를 바꾸세요.

## 주소 연결 (deoff.linked.co.kr)
linked.co.kr DNS에 아래 한 줄을 추가하고, 저장소 Settings → Pages 에서 Source를 `main` / `/ (root)`로 저장 → Custom domain `deoff.linked.co.kr` 확인 → **Enforce HTTPS** 체크.

| 종류 | 호스트 | 값 |
|---|---|---|
| CNAME | deoff | supersekang-cyber.github.io |
