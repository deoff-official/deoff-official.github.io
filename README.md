# DEOFF 출고·CS 대시보드

출고/CS 엑셀을 업로드 담당자가 올리면 저장되고, 등록된 직원 모두의 화면에 실시간으로 반영되는 웹 대시보드입니다.

- 화면: GitHub Pages (이 저장소)
- 데이터·로그인: Supabase
- 엑셀 원본은 저장하지 않습니다. 대시보드에 필요한 항목만 저장하고, 고객 이름은 가리며, 연락처·주소는 읽지도 저장하지도 않습니다.
- 업로드할 때마다 일자·시간, 파일명, 줄 수, 올린 사람이 기록됩니다. 데이터는 최근 7일(날짜별 마지막 업로드)치를 보관해 되돌릴 수 있습니다.

## 처음 설정 (한 번만)

### 1. Supabase 프로젝트 만들기
1. https://supabase.com 가입 → New project (지역: Northeast Asia (Seoul))
2. 프로젝트가 만들어지면 **SQL Editor** → `supabase/schema.sql` 내용을 전부 붙여넣고 **Run**
3. 같은 SQL Editor에서 직원 등록 (이메일은 실제 주소로):
   ```sql
   insert into public.members (email, name, role) values
     ('업로드담당자@메일', '안세강', 'uploader'),
     ('직원1@메일', '김직원', 'viewer');
   ```
   - `uploader`: 엑셀을 올리는 사람 (1명)
   - `viewer`: 보기만 하는 직원

### 2. 로그인 설정
**Authentication → URL Configuration**
- Site URL: `https://deoff.linked.co.kr`
- Redirect URLs: `https://deoff.linked.co.kr/**`

### 3. 키 넣기
**Project Settings → API** 에서 `Project URL`과 `anon public` 키를 복사해 `config.js`에 넣습니다.
`service_role` 키는 절대 넣지 마세요.

## 직원 추가·변경
SQL Editor에서:
```sql
insert into public.members (email, name, role) values ('새직원@메일', '이름', 'viewer');
update public.members set role = 'uploader' where email = '담당자@메일';
delete from public.members where email = '퇴사자@메일';
```

## 주소: https://deoff.linked.co.kr
이 저장소의 `CNAME` 파일에 주소가 들어 있습니다. linked.co.kr 도메인 관리(DNS) 화면에 아래 한 줄을 추가하세요.

| 종류 | 호스트(이름) | 값 |
|---|---|---|
| CNAME | deoff | supersekang-cyber.github.io |

DNS가 반영되면(수 분~최대 하루) GitHub 저장소 Settings → Pages 에서 Custom domain이 `deoff.linked.co.kr`로 확인되고, **Enforce HTTPS**를 켜면 끝입니다.
