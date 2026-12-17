-- archery_club 데이터베이스 생성
-- 교수님 linkgallery_실습 파일에서 참고함
DROP DATABASE IF EXISTS archery_club;
CREATE DATABASE archery_club DEFAULT CHARACTER SET utf8mb4;
USE archery_club;

-- 1. 회원
CREATE TABLE 회원 (
    회원ID VARCHAR(20) NOT NULL,
    이름 VARCHAR(30) NOT NULL,
    연락처 VARCHAR(20) NOT NULL,
    가입일 DATE NOT NULL,
    PRIMARY KEY (회원ID)
);

-- 2. 동호회
CREATE TABLE 동호회 (
    동호회ID VARCHAR(20) NOT NULL,
    동호회명 VARCHAR(50) NOT NULL,
    소개 TEXT, -- 인터넷에서 찾아옴.. 수업에서도 배웠나? 
    운영상태 VARCHAR(20) DEFAULT '운영중',
    회계잔액 INT DEFAULT 0, -- 회계내역에 동호회가 외부키라 회계내역 외부키 필요x
    PRIMARY KEY (동호회ID)
);

-- 3. 운영진 (외부 지도자도 회원 테이블에 등록 전제)
CREATE TABLE 운영진 (
    운영진ID VARCHAR(20) NOT NULL,
    회원ID VARCHAR(20) NOT NULL,
    동호회ID VARCHAR(20) NOT NULL,
    직책 VARCHAR(30) NOT NULL, -- 회장 / 부회장 / 총무 / 기획 / 홍보 / 기록 / 지도자 
    활동시작일 DATE NOT NULL,
    활동종료일 DATE NULL, -- 활동종료하기 전까진 정보가 없기에 때문에 NULL 허용
    PRIMARY KEY (운영진ID),
    FOREIGN KEY (회원ID) REFERENCES 회원(회원ID),
    FOREIGN KEY (동호회ID) REFERENCES 동호회(동호회ID)
);

-- 4. 가입 ([관계] 회원 N:M 동호회) 
CREATE TABLE 가입 (
    회원ID VARCHAR(20) NOT NULL,
    동호회ID VARCHAR(20) NOT NULL,
    가입일 DATE NOT NULL,
    가입상태 VARCHAR(20) DEFAULT '활동중',
    PRIMARY KEY (회원ID, 동호회ID), -- 교수님 linkgallery_실습 파일에서 참고함
    FOREIGN KEY (회원ID) REFERENCES 회원(회원ID),
    FOREIGN KEY (동호회ID) REFERENCES 동호회(동호회ID)
);

-- 5. 회계내역
CREATE TABLE 회계내역 (
    회계내역ID VARCHAR(20) NOT NULL,
    동호회ID VARCHAR(20) NOT NULL,
    운영진ID VARCHAR(20) NOT NULL,
    구분 VARCHAR(10) NOT NULL, -- 수입 / 지출
    금액 INT NOT NULL,
    적요 VARCHAR(100) NOT NULL, -- 간단한 메모: 이유, 목적 / 공용 회계 장부라 투명성을 위해 무조건 적게 하려고 NOT NULL로 함
    거래일 DATE NOT NULL,
    PRIMARY KEY (회계내역ID),
    FOREIGN KEY (동호회ID) REFERENCES 동호회(동호회ID),
    FOREIGN KEY (운영진ID) REFERENCES 운영진(운영진ID)
);

-- 6. 회비납부 ([관계] 회원 1:N 회계내역)
CREATE TABLE 회비납부 (
    납부ID VARCHAR(20) NOT NULL,
    회원ID VARCHAR(20) NOT NULL,
    동호회ID VARCHAR(20) NOT NULL, -- 동호회 여러개 가입된 회원은 납부한거 구별하기 어려워서 동호회 외래키 추가함
    회계내역ID VARCHAR(20) NULL, -- 미납이 있을 수 있기 때문에 NULL 허용
    납부일 DATE,
    납부금액 INT NOT NULL,
    납부상태 VARCHAR(20) NOT NULL, -- 납부 / 환불 / 미납
    PRIMARY KEY (납부ID),
    FOREIGN KEY (회원ID) REFERENCES 회원(회원ID),
    FOREIGN KEY (동호회ID) REFERENCES 동호회(동호회ID),
    FOREIGN KEY (회계내역ID) REFERENCES 회계내역(회계내역ID)
);

-- 7. 재무 ([관계] 운영진 N:M 회계내역) -> 운영진 여러 명(총무, 회장, 부회장)이 여러건의 회계내역을 결제,정산할 수 있기에 다대다 
CREATE TABLE 재무 (
    재무ID VARCHAR(20) NOT NULL,
    운영진ID VARCHAR(20) NOT NULL,
    회계내역ID VARCHAR(20) NULL,
    납부기한 DATE NOT NULL,
    납부여부 VARCHAR(20) NOT NULL, -- 완료 / 미납
    거래처 VARCHAR(50) NOT NULL, -- 개인 / 기관 / 기업 
    품목 VARCHAR(100) NOT NULL,
    청구금액 INT NOT NULL,
    PRIMARY KEY (재무ID),
    FOREIGN KEY (운영진ID) REFERENCES 운영진(운영진ID),
    FOREIGN KEY (회계내역ID) REFERENCES 회계내역(회계내역ID)
);

-- 8. 공지사항
CREATE TABLE 공지사항 (
    공지ID VARCHAR(20) NOT NULL,
    동호회ID VARCHAR(20) NOT NULL,
    운영진ID VARCHAR(20) NOT NULL,
    유형 VARCHAR(20) NOT NULL, -- 공지 / 안전수칙 / 교육자료 / 홍보
    제목 VARCHAR(100) NOT NULL,
    내용 TEXT NOT NULL,
    작성일 DATE NOT NULL,
    PRIMARY KEY (공지ID),
    FOREIGN KEY (동호회ID) REFERENCES 동호회(동호회ID),
    FOREIGN KEY (운영진ID) REFERENCES 운영진(운영진ID)
);

-- 9. 모집
CREATE TABLE 모집 (
    모집ID VARCHAR(20) NOT NULL,
    동호회ID VARCHAR(20) NOT NULL,
    모집제목 VARCHAR(100) NOT NULL,
    모집인원 INT NOT NULL,
    모집기간 VARCHAR(50) NOT NULL,
    PRIMARY KEY (모집ID),
    FOREIGN KEY (동호회ID) REFERENCES 동호회(동호회ID)
);

-- 10. 지원 ([관계] 회원 N:M 모집) -> 회원 여러 명이 여러개의 동아리에 지원 할 수 있기에 다대다
CREATE TABLE 지원 (
    회원ID VARCHAR(20) NOT NULL,
    모집ID VARCHAR(20) NOT NULL,
    지원일 DATE NOT NULL,
    합격여부 VARCHAR(20) DEFAULT '심사중',
    PRIMARY KEY (회원ID, 모집ID),
    FOREIGN KEY (회원ID) REFERENCES 회원(회원ID),
    FOREIGN KEY (모집ID) REFERENCES 모집(모집ID)
);

-- 11. 활동
CREATE TABLE 활동 (
    활동ID VARCHAR(20) NOT NULL,
    동호회ID VARCHAR(20) NOT NULL,
    운영진ID VARCHAR(20) NULL, -- MT나 회식 같이 운영진이 없을 수 있는 활동들이 있기 때문에 NULL로 둠
    활동명 VARCHAR(100) NOT NULL,
    활동유형 VARCHAR(30) NOT NULL, -- 정기연습 / 대회 / MT / 회식 / 교육
    장소 VARCHAR(100),
    활동일 DATE NOT NULL,
    활동상태 VARCHAR(20) DEFAULT '예정',
    PRIMARY KEY (활동ID),
    FOREIGN KEY (동호회ID) REFERENCES 동호회(동호회ID),
    FOREIGN KEY (운영진ID) REFERENCES 운영진(운영진ID)
);

-- 12. 활동참여 ([관계] 회원 N:M 활동) -> 회원 여러명이 여러개의 활동에 참여 가능하기에 다대다 
CREATE TABLE 활동참여 (
    회원ID VARCHAR(20) NOT NULL,
    활동ID VARCHAR(20) NOT NULL,
    신청일 DATE NOT NULL,
    승인상태 VARCHAR(20) DEFAULT '대기',
    출석여부 VARCHAR(10) DEFAULT '미정',
    이수여부 VARCHAR(10) NULL, -- MT나 회식, 정기연습 같은 일반 활동에는 '이수'라는 개념이 없음 이수는 교육 유형일때만 
    PRIMARY KEY (회원ID, 활동ID),
    FOREIGN KEY (회원ID) REFERENCES 회원(회원ID),
    FOREIGN KEY (활동ID) REFERENCES 활동(활동ID)
);

-- 13. 국궁장
CREATE TABLE 국궁장 (
    국궁장ID VARCHAR(20) NOT NULL,
    국궁장명 VARCHAR(50) NOT NULL,
    위치 VARCHAR(100) NOT NULL,
    운영시간 VARCHAR(50), 
    PRIMARY KEY (국궁장ID)
);

-- 14. 국궁장등록 ([관계] 동호회 N:M 국궁장)
CREATE TABLE 국궁장등록 (
    동호회ID VARCHAR(20) NOT NULL,
    국궁장ID VARCHAR(20) NOT NULL,
    등록일 DATE NOT NULL,
    등록상태 VARCHAR(20) DEFAULT '등록완료',
    PRIMARY KEY (동호회ID, 국궁장ID),
    FOREIGN KEY (동호회ID) REFERENCES 동호회(동호회ID),
    FOREIGN KEY (국궁장ID) REFERENCES 국궁장(국궁장ID)
);

-- 15. 시설이용 ([관계] 회원 N:M 국궁장)
CREATE TABLE 시설이용 (
    이용ID VARCHAR(20) NOT NULL,
    회원ID VARCHAR(20) NOT NULL,
    국궁장ID VARCHAR(20) NOT NULL,
    이용일 DATE NOT NULL,
    이용상태 VARCHAR(20) DEFAULT '이용완료',
    PRIMARY KEY (이용ID),
    FOREIGN KEY (회원ID) REFERENCES 회원(회원ID),
    FOREIGN KEY (국궁장ID) REFERENCES 국궁장(국궁장ID)
);

-- 16. 장비
CREATE TABLE 장비 (
    장비ID VARCHAR(20) NOT NULL,
    동호회ID VARCHAR(20) NULL, -- 동호회 사비로 산 장비를 사용할 수도 안할 수도
    국궁장ID VARCHAR(20) NULL, -- 국궁장에서 장비를 대여 할 수도 안할 수도 있기 때문에
    장비명 VARCHAR(50) NOT NULL,
    종류 VARCHAR(20) NOT NULL, -- 활 / 화살 / 깍지
    규격 VARCHAR(30), -- 파운드 / 사이즈 
    장비상태 VARCHAR(20) DEFAULT '정상',
    PRIMARY KEY (장비ID),
    FOREIGN KEY (동호회ID) REFERENCES 동호회(동호회ID),
    FOREIGN KEY (국궁장ID) REFERENCES 국궁장(국궁장ID)
);

-- 17. 장비대여 ([관계] 회원 N:M 장비) -> 장비가 활하나가 아니라 깍지도 있고 화살도 있어서 일단 다대다로 해둠
CREATE TABLE 장비대여 (
    대여ID VARCHAR(20) NOT NULL,
    회원ID VARCHAR(20) NOT NULL,
    장비ID VARCHAR(20) NOT NULL,
    대여일 DATE NOT NULL,
    반납일 DATE NULL, -- 대여중인 상태에선 아직 반납일이 없어서 NULL 
    PRIMARY KEY (대여ID),
    FOREIGN KEY (회원ID) REFERENCES 회원(회원ID),
    FOREIGN KEY (장비ID) REFERENCES 장비(장비ID)
);

-- 18. 장비입고요청 ([관계] 회원 M:N 동호회) -> 회원 한 명이 여러 동호회에 입고요청 할 수 있고 동호회 하나도 여러 회원이 입고 요청 할 수 있어서 다대다
CREATE TABLE 장비입고요청 (
    요청ID VARCHAR(20) NOT NULL,
    회원ID VARCHAR(20) NOT NULL,
    동호회ID VARCHAR(20) NOT NULL,
    희망장비명 VARCHAR(50) NOT NULL,
    희망규격 VARCHAR(30),
    요청일 DATE NOT NULL,
    처리상태 VARCHAR(20) DEFAULT '대기',
    운영진ID VARCHAR(20) NULL, -- 운영진이 확인,승인하지 않은 상태가 있기에 NULL 
    PRIMARY KEY (요청ID),
    FOREIGN KEY (회원ID) REFERENCES 회원(회원ID),
    FOREIGN KEY (동호회ID) REFERENCES 동호회(동호회ID),
    FOREIGN KEY (운영진ID) REFERENCES 운영진(운영진ID)
);

-- 19. 안전신고
CREATE TABLE 안전신고 (
    신고ID VARCHAR(20) NOT NULL,
    회원ID VARCHAR(20) NOT NULL,
    동호회ID VARCHAR(20) NOT NULL,
    국궁장ID VARCHAR(20) NOT NULL,
    신고유형 VARCHAR(30) NOT NULL, -- 장비파손 / 시설위험 / 수칙위반 / 부상발생
    신고내용 TEXT NOT NULL,
    신고일 DATE NOT NULL,
    처리상태 VARCHAR(20) DEFAULT '접수',
    PRIMARY KEY (신고ID),
    FOREIGN KEY (회원ID) REFERENCES 회원(회원ID),
    FOREIGN KEY (동호회ID) REFERENCES 동호회(동호회ID),
    FOREIGN KEY (국궁장ID) REFERENCES 국궁장(국궁장ID)
);

-- 20. 안전조치 ([관계] 운영진 N:M 안전신고)
CREATE TABLE 안전조치 (
    조치ID VARCHAR(20) NOT NULL,
    신고ID VARCHAR(20) NOT NULL,
    운영진ID VARCHAR(20) NOT NULL,
    조치내용 TEXT NOT NULL,
    조치일 DATE NOT NULL,
    PRIMARY KEY (조치ID),
    FOREIGN KEY (신고ID) REFERENCES 안전신고(신고ID),
    FOREIGN KEY (운영진ID) REFERENCES 운영진(운영진ID)
);

-- 21. 문의
CREATE TABLE 문의 (
    문의ID VARCHAR(20) NOT NULL,
    회원ID VARCHAR(20) NOT NULL,
    동호회ID VARCHAR(20) NOT NULL,
    유형 VARCHAR(20) DEFAULT '일반문의', -- 일반문의 / 건의사항
    문의내용 TEXT NOT NULL,
    문의일 DATE NOT NULL,
    처리상태 VARCHAR(20) DEFAULT '답변대기',
    PRIMARY KEY (문의ID),
    FOREIGN KEY (회원ID) REFERENCES 회원(회원ID),
    FOREIGN KEY (동호회ID) REFERENCES 동호회(동호회ID)
);

-- 22. 문의답변
CREATE TABLE 문의답변 (
    답변ID VARCHAR(20) NOT NULL,
    문의ID VARCHAR(20) NOT NULL,
    운영진ID VARCHAR(20) NOT NULL,
    답변내용 TEXT NOT NULL,
    답변일 DATE NOT NULL,
    PRIMARY KEY (답변ID),
    FOREIGN KEY (문의ID) REFERENCES 문의(문의ID),
    FOREIGN KEY (운영진ID) REFERENCES 운영진(운영진ID)
);

