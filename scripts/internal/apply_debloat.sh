
# Hapus folder aplikasi/media non-inti (~1.8 GB) agar ext4 muat di super a52xq
for item in \
  system/system/preload system/system/hidden system/system/cameradata \
  system/system/tts system/system/media/video \
  system/system/app/SamsungNotes system/system/priv-app/LiveTranscribe \
  system/system/app/VoiceNote_5.0 system/system/priv-app/SamsungBilling \
  system/system/priv-app/SamsungCloudClient system/system/priv-app/SCloudService \
  system/system/priv-app/ShareLive system/system/priv-app/SmartSwitchAgent \
  system/system/priv-app/SmartSwitchAssistant system/system/priv-app/Bixby \
  system/system/priv-app/BixbyInterpreter system/system/priv-app/BixbyVisionFramework3.5 \
  system/system/app/BixbyWakeup system/system/priv-app/AREmoji \
  system/system/priv-app/AREmojiEditor system/system/priv-app/AvatarEmojiSticker \
  system/system/app/ARZone system/system/priv-app/GameHome \
  system/system/priv-app/KidsHome_Installer system/system/priv-app/SamsungPass \
  system/system/priv-app/SamsungPassAutofill_v1 system/system/app/DictDiotek \
  system/system/priv-app/PhotoRemasterService system/system/priv-app/LiveDrawing \
  system/system/app/SBrowser system/system/priv-app/YourPhone_P1_5 \
  system/system/priv-app/Routine system/system/app/SamsungTTS \
  system/system/priv-app/SecLiveWallpapersPicker system/system/priv-app/ThemeStore \
  system/system/priv-app/GalaxyStore system/system/priv-app/OneDrive_Samsung_v3 \
  system/system/priv-app/Microsoft_Office_Word system/system/priv-app/Microsoft_Office_Excel \
  system/system/priv-app/Microsoft_Office_PowerPoint system/system/priv-app/FBAppManager_NS \
  system/system/priv-app/FBInstaller_NS system/system/priv-app/FBServices \
  system/system/app/FBInstagram_stub system/system/app/FBMessenger_stub \
  system/system/app/Netflix_stub system/system/app/Spotify_stub \
  system/system/app/YouTube system/system/priv-app/Velvet \
  system/system/app/Chrome system/system/app/Maps system/system/app/Gmail2 \
  system/system/app/Drive system/system/app/Photos system/system/app/Videos \
  system/system/app/Music2 product/app/YouTube product/app/Chrome \
  product/app/Maps product/app/Gmail2 product/app/Drive product/app/Photos \
  product/app/Videos product/app/Music2 product/priv-app/Velvet; do
  rm -rf "$WORK_DIR/$item"
done
