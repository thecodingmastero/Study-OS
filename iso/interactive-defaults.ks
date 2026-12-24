# Install the StudyOS image stored on the ISO. Disk and user stay interactive.
# target-imgref is where updates will come from; a registry arrives in M3.
bootc --source-imgref containers-storage:localhost/studyos:dev --target-imgref localhost/studyos:dev
