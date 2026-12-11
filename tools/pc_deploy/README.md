# PC 반영 도구 (v0.27.0부터)

파일이 많을 때(수백 개 이상) PC에 한 번에 반영하는 방법.
1. 바뀐 파일을 프로젝트 폴더 기준 경로로 zip(무압축, 한 개 22MB 이하) `deploy_partN.zip`에 나눠 담는다 (v0.31부터 이름 고정 · 백업 폴더 이름은 deploy_backup.txt, 지울 파일은 deploy_delete.txt).
2. zip들과 이 폴더의 `project.godot`·`unzip.tscn`·`unzip.gd`를 PC `RealmBlitz\_deploy_tool\`에 올린다.
3. Godot MCP `run_project`로 `_deploy_tool`을 실행 → 한 단계 위(프로젝트 폴더)에 풀고 `deploy_log.txt`(개수·오류)와 `deploy_md5.txt`를 남긴 뒤 종료.
4. 먼저 로컬에서 같은 zip으로 시험해 md5 목록을 만들어 두고, PC 쪽 `deploy_md5.txt` 크기·`deploy_log.txt`와 비교.
주의: Godot가 쓴 파일은 브리지에서 '하드링크'로 보여 바로 가져오기(stage)가 거절될 수 있음 → 크기 비교(device_list_dir)로 확인.
