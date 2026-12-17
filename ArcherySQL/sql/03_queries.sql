-- 국궁 동호회 운영시스템 조회 및 JOIN 쿼리

SET NAMES utf8mb4;
USE archery_club;

-- [단일 조회 1] 회원 가입일 최신순 정렬 (최근 가입한 신입 회원 확인)
SELECT 회원ID, 이름, 연락처, 가입일
FROM 회원
ORDER BY 가입일 DESC;

-- [단일 조회 2] 대여 가능한 '정상' 장비만 조회 (수리필요/파손 장비 제외)
SELECT 장비ID, 장비명, 종류, 규격, 장비상태
FROM 장비
WHERE 장비상태 = '정상'
ORDER BY 종류 ASC;

-- [JOIN 1] 동호회별 회비 미납자 명단 및 연락처 조회 ★(수정된 동호회ID 반영!)
-- 목적: 동호회에 여러 곳 가입한 회원이라도 '어느 동호회' 회비를 미납했는지 정확히 파악하여 안내하기 위함
SELECT c.동호회명, m.회원ID, m.이름, m.연락처, p.납부금액, p.납부상태
FROM 회비납부 p
JOIN 회원 m ON p.회원ID = m.회원ID
JOIN 동호회 c ON p.동호회ID = c.동호회ID
WHERE p.납부상태 = '미납'
ORDER BY c.동호회명 ASC;

-- [JOIN 2] 동호회별 현재 '활동중'인 회원 목록 조회 (탈퇴/휴회 회원 제외)
-- 목적: 운영진이 실제 활동 가능한 인원 규모(장소 대여, 회식 등)를 파악하기 위함
SELECT c.동호회명, m.이름, m.연락처, j.가입일, j.가입상태
FROM 가입 j
JOIN 회원 m ON j.회원ID = m.회원ID
JOIN 동호회 c ON j.동호회ID = c.동호회ID
WHERE j.가입상태 = '활동중'
ORDER BY c.동호회명 ASC, j.가입일 ASC;

-- [JOIN 3] 교육 활동 참여자 출석 및 이수 현황 조회
-- 목적: 신입 안전/기초 교육 이수 여부를 확인하여 자율 연습 가능 대상자를 파악하기 위함
SELECT m.이름, a.활동명, p.승인상태, p.출석여부, p.이수여부
FROM 활동참여 p
JOIN 회원 m ON p.회원ID = m.회원ID
JOIN 활동 a ON p.활동ID = a.활동ID
WHERE a.활동유형 = '교육'
ORDER BY p.이수여부 DESC;

-- [JOIN 4] 안전신고 접수 및 운영진 조치 내역 통합 조회
-- 목적: 접수된 안전신고에 대해 어떤 운영진이 언제, 어떤 조치를 완료했는지 이력을 투명하게 확인하기 위함
SELECT s.신고ID, s.신고유형, s.신고내용, t.조치내용, t.조치일, m.이름 AS 조치운영진
FROM 안전신고 s
JOIN 안전조치 t ON s.신고ID = t.신고ID
JOIN 운영진 o ON t.운영진ID = o.운영진ID
JOIN 회원 m ON o.회원ID = m.회원ID
ORDER BY t.조치일 DESC;

-- [JOIN 5] 동호회별 수입·지출 총액 집계 (회계 투명성 검증)
-- 목적: 동호회별 수입/지출 합계를 계산하여 회계 잔액의 정확성을 검증하기 위함
SELECT c.동호회명, a.구분, SUM(a.금액) AS 총금액
FROM 회계내역 a
JOIN 동호회 c ON a.동호회ID = c.동호회ID
GROUP BY c.동호회명, a.구분
ORDER BY c.동호회명 ASC, a.구분 ASC;

-- [JOIN 6] 모집 공고별 지원자 및 합격 여부 조회
-- 목적: 동호회 모집 공고에 지원한 인원들의 합격/불합격/심사중 현황을 한눈에 확인하기 위함
SELECT c.동호회명, r.모집제목, m.이름 AS 지원자, s.지원일, s.합격여부
FROM 지원 s
JOIN 모집 r ON s.모집ID = r.모집ID
JOIN 동호회 c ON r.동호회ID = c.동호회ID
JOIN 회원 m ON s.회원ID = m.회원ID
ORDER BY c.동호회명 ASC, s.합격여부 ASC;

-- [JOIN 7] 회원 문의 및 운영진 답변 현황 조회 (LEFT JOIN: 아직 답변 안 달린 문의도 포함)
-- 목적: 답변 완료된 문의는 답변 내용을 함께 보고, 아직 답변대기/처리중인 문의도 누락 없이 확인하기 위함
SELECT q.문의ID, c.동호회명, m.이름 AS 작성자, q.유형, q.문의내용, q.처리상태, a.답변내용, a.답변일
FROM 문의 q
JOIN 동호회 c ON q.동호회ID = c.동호회ID
JOIN 회원 m ON q.회원ID = m.회원ID
LEFT JOIN 문의답변 a ON q.문의ID = a.문의ID
ORDER BY q.문의일 DESC;