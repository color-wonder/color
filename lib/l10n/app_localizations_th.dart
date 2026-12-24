// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Thai (`th`).
class AppLocalizationsTh extends AppLocalizations {
  AppLocalizationsTh([String locale = 'th']) : super(locale);

  @override
  String get chatThinkingMessage => 'กำลังคิด…';

  @override
  String get preparingSelectedPhotos => 'กำลังเตรียมรูปภาพ…';

  @override
  String get selectedPhotosPreparationFailed =>
      'ไม่สามารถเตรียมรูปภาพบางรูปได้ โปรดลองอีกครั้งหรือลบรูปภาพที่ทำเครื่องหมายไว้';

  @override
  String get timesLabel => 'ครั้ง';

  @override
  String modelSetAsDefault(Object modelId) {
    return 'ตั้ง $modelId เป็นโมเดลเริ่มต้น';
  }

  @override
  String get retry => 'ลองอีกครั้ง';

  @override
  String get unknownModel => 'โมเดลที่ไม่รู้จัก';

  @override
  String get notSet => 'ยังไม่ได้ตั้งค่า';

  @override
  String get confirmClear => 'ยืนยันการล้าง';

  @override
  String get confirmClearTokenMessage =>
      'ล้างผู้ใช้ปัจจุบัน? คุณจะต้องป้อนรหัสผู้ใช้อีกครั้ง';

  @override
  String get cancel => 'ยกเลิก';

  @override
  String get confirm => 'ยืนยัน';

  @override
  String get tokenCleared => 'ล้างผู้ใช้แล้ว';

  @override
  String clearTokenFailed(Object error) {
    return 'ล้างผู้ใช้ล้มเหลว: $error';
  }

  @override
  String get selectDateRangeOptional => 'เลือกช่วงวันที่ (ไม่บังคับ):';

  @override
  String get startDate => 'วันที่เริ่มต้น';

  @override
  String get endDate => 'วันที่สิ้นสุด';

  @override
  String get select => 'เลือก';

  @override
  String get processLimitOptional => 'ขีดจำกัดการประมวลผล (ไม่บังคับ)';

  @override
  String get leaveEmptyForAll => 'เว้นว่างเพื่อประมวลผลทั้งหมด';

  @override
  String get startProcessing => 'เริ่มประมวลผล';

  @override
  String get userIdNotFound => 'ไม่พบรหัสผู้ใช้';

  @override
  String createTaskFailed(Object error) {
    return 'สร้างงานล้มเหลว: $error';
  }

  @override
  String get reprocessCards => 'ประมวลผลบัตรใหม่';

  @override
  String get reprocessCardsTaskCreated =>
      'คิวคำขอประมวลผลใหม่ใน Super Agent แล้ว';

  @override
  String get reprocessCardsDownstreamMode => 'ขอบเขต';

  @override
  String get reprocessCardsCardOnly => 'เฉพาะบัตร';

  @override
  String get reprocessCardsCardOnlyDesc =>
      'ขอให้ Super Agent ตรวจสอบและสร้างบัตรไทม์ไลน์ที่เลือกใหม่';

  @override
  String get reprocessCardsRerunDownstream => 'บัตรและการติดตามที่เกี่ยวข้อง';

  @override
  String get reprocessCardsRerunDownstreamDesc =>
      'ขอให้ Super Agent พิจารณาการอัปเดต PKM และข้อมูลเชิงลึกที่เกี่ยวข้องเมื่อจำเป็น';

  @override
  String get reanalyzeMediaAssets => 'อ่านไฟล์แนบสื่ออีกครั้ง';

  @override
  String get reanalyzeMediaAssetsDesc =>
      'ขอให้ Super Agent ตรวจสอบสื่อที่แนบอีกครั้งเมื่อสร้างบัตรใหม่';

  @override
  String get regenerateComments => 'สร้างความคิดเห็นใหม่';

  @override
  String get regenerateCommentsTaskCreated =>
      'สร้างงานสร้างความคิดเห็นใหม่แล้ว กำลังทำงานในพื้นหลัง';

  @override
  String get rebuildSearchIndex => 'สร้างดัชนีการค้นหาใหม่';

  @override
  String get rebuildSearchIndexSuccess => 'สร้างดัชนีการค้นหาใหม่สำเร็จ';

  @override
  String get rebuildSearchIndexFailed => 'สร้างดัชนีการค้นหาใหม่ล้มเหลว';

  @override
  String get clearData => 'ล้างข้อมูล';

  @override
  String get confirmClearDataMessage => 'ล้างข้อมูล?';

  @override
  String get confirmClearDataDeletesWorkspaceMessage =>
      'ข้อมูลพื้นที่ทำงานในเครื่องทั้งหมดของผู้ใช้ปัจจุบันจะถูกลบ รวมถึงบัตร สื่อ ไฟล์ความรู้ ข้อมูลเชิงลึก ความทรงจำ ประวัติแชท และสถานะระบบ\n\nการดำเนินการนี้ไม่สามารถยกเลิกได้!';

  @override
  String get clearFailedAgentContexts => 'ล้างบริบทการสนทนาที่ล้มเหลว';

  @override
  String get confirmClearFailedAgentContextsMessage =>
      'ล้างบริบทการสนทนาที่บันทึกไว้สำหรับ Insight และ Schedule agents? มีประโยชน์หลังเปลี่ยนโมเดลเมื่อข้อความ agent ก่อนหน้าไม่เข้ากัน ข้อเท็จจริง บัตร ความรู้ ความทรงจำ และการตั้งค่าโมเดลจะไม่ถูกลบ';

  @override
  String failedAgentContextsCleared(Object count) {
    return 'ล้างบริบทการสนทนาที่บันทึกไว้ $count รายการ';
  }

  @override
  String clearFailedAgentContextsFailed(Object error) {
    return 'ล้างบริบทการสนทนาล้มเหลว: $error';
  }

  @override
  String get cloneToTestUser => 'โคลนไปยังผู้ใช้ทดสอบ';

  @override
  String get confirmCloneToTestUserMessage =>
      'คัดลอกพื้นที่ทำงานปัจจุบันไปยังผู้ใช้ทดสอบในเครื่องใหม่และสลับไปใช้ สถานะ runtime ของ agent จะไม่ถูกคัดลอก ข้อมูลผู้ใช้ปัจจุบันของคุณจะไม่ถูกแก้ไข';

  @override
  String get testUserIdLabel => 'รหัสผู้ใช้ทดสอบ';

  @override
  String get testUserIdHelper => 'ใช้ตัวอักษร ตัวเลข ขีดกลาง หรือขีดล่าง';

  @override
  String get testUserIdInvalid =>
      'ใช้ได้เฉพาะตัวอักษร ตัวเลข ขีดกลาง หรือขีดล่าง';

  @override
  String get overwriteExistingTestUser => 'แทนที่ผู้ใช้ทดสอบที่มี ID เดียวกัน';

  @override
  String testUserCloneSuccess(Object userId) {
    return 'สลับไปยังผู้ใช้ทดสอบ $userId แล้ว';
  }

  @override
  String testUserCloneFailed(Object error) {
    return 'โคลนผู้ใช้ทดสอบล้มเหลว: $error';
  }

  @override
  String get dataClearedSuccess => 'ล้างข้อมูลสำเร็จ';

  @override
  String clearDataFailed(Object error) {
    return 'ล้างข้อมูลล้มเหลว: $error';
  }

  @override
  String get personalCenter => 'ศูนย์ส่วนตัว';

  @override
  String get personalSignature => 'ลายเซ็นส่วนตัว';

  @override
  String get personalSignaturePlaceholder => 'แตะเพื่อเพิ่มลายเซ็นส่วนตัว';

  @override
  String get personalSignatureHint => 'เขียนประโยคสั้น ๆ เกี่ยวกับตัวคุณ';

  @override
  String get viewLogs => 'ดูบันทึก';

  @override
  String get systemAuthorization => 'การอนุญาตระบบ';

  @override
  String get aiCharacterConfig => 'การกำหนดค่าตัวละคร AI';

  @override
  String get modelConfig => 'การกำหนดค่าโมเดล';

  @override
  String get agentConfig => 'การกำหนดค่า Agent';

  @override
  String get experimentalLab => 'Labs';

  @override
  String get experimentalLabDescription =>
      'ฟีเจอร์ทดลองที่อาจเปลี่ยนแปลงหรือย้ายในภายหลัง';

  @override
  String get modelUsageStats => 'สถิติการใช้โมเดล';

  @override
  String get asyncTaskList => 'รายการงานแบบอะซิงโครนัส';

  @override
  String get clearLocalToken => 'ล้างผู้ใช้';

  @override
  String get insightCardTemplates => 'เทมเพลตบัตรข้อมูลเชิงลึก';

  @override
  String get timelineCardTemplates => 'เทมเพลตบัตรไทม์ไลน์';

  @override
  String get logViewer => 'ตัวดูบันทึก';

  @override
  String get autoRefresh => 'รีเฟรชอัตโนมัติ';

  @override
  String get lineCount => 'จำนวนบรรทัด: ';

  @override
  String get all => 'ทั้งหมด';

  @override
  String get schedule => 'ตารางเวลา';

  @override
  String get appLockConfig => 'การกำหนดค่าการล็อกแอป';

  @override
  String loadStatsFailed(Object error) {
    return 'โหลดสถิติล้มเหลว: $error';
  }

  @override
  String get overview => 'ภาพรวม';

  @override
  String get daily => 'รายวัน';

  @override
  String get modelStatsByAgent => 'ตาม agent';

  @override
  String get detail => 'รายละเอียด';

  @override
  String get date => 'วันที่';

  @override
  String get agent => 'Agent';

  @override
  String get noData => 'ไม่มีข้อมูล';

  @override
  String get totalCalls => 'การเรียกทั้งหมด';

  @override
  String get calls => 'การโทร';

  @override
  String callsCount(Object count) {
    return '$count สาย';
  }

  @override
  String get selectDateRange => 'เลือกช่วงวันที่';

  @override
  String get totalTokens => 'โทเค็นทั้งหมด';

  @override
  String get cacheRate => 'อัตราแคช';

  @override
  String get promptTokens => 'โทเค็น prompt';

  @override
  String get completionTokens => 'โทเค็นการตอบ';

  @override
  String get cachedTokens => 'โทเค็นที่แคช';

  @override
  String get thoughtTokens => 'โทเค็นความคิด';

  @override
  String get prompt => 'Prompt';

  @override
  String get completion => 'การเสร็จสมบูรณ์';

  @override
  String get cached => 'แคชแล้ว';

  @override
  String get thought => 'ความคิด';

  @override
  String get model => 'โมเดล';

  @override
  String get scene => 'ฉาก';

  @override
  String get sceneId => 'รหัสฉาก';

  @override
  String get tokenUsage => 'การใช้โทเค็น';

  @override
  String get handler => 'Handler';

  @override
  String get modelBreakdown => 'รายละเอียดโมเดล';

  @override
  String get callDetails => 'รายละเอียดการโทร';

  @override
  String recordDetailsTitle(Object scene) {
    return 'รายละเอียดบันทึก: $scene';
  }

  @override
  String saveLlmConfigFailed(Object error) {
    return 'บันทึกการกำหนดค่า LLM ล้มเหลว: $error';
  }

  @override
  String get webHtmlPreviewUnavailable =>
      'ไม่สามารถแสดงตัวอย่าง HTML บนเว็บได้ โปรดดูบนมือถือ';

  @override
  String saveUserInfoFailed(Object error) {
    return 'บันทึกข้อมูลผู้ใช้ล้มเหลว: $error';
  }

  @override
  String get totalEstimatedCost => 'ค่าใช้จ่ายโดยประมาณทั้งหมด';

  @override
  String get close => 'ปิด';

  @override
  String get totalTokenConsumption => 'การใช้โทเค็นทั้งหมด';

  @override
  String get dataLoadFailedRetry =>
      'โหลดข้อมูลล้มเหลว โปรดลองอีกครั้งในภายหลัง';

  @override
  String get timelineLoadFailedRetry =>
      'โหลดไทม์ไลน์ล้มเหลว โปรดลองอีกครั้งในภายหลัง';

  @override
  String get newPerspective => 'มุมมองใหม่';

  @override
  String get startPoint => 'จุดเริ่มต้น';

  @override
  String get endPoint => 'จุดสิ้นสุด';

  @override
  String get originalInput => 'ข้อมูลป้อนเดิม';

  @override
  String get referenceContent => 'เนื้อหาอ้างอิง';

  @override
  String referenceWithTitle(Object title) {
    return 'อ้างอิง: $title';
  }

  @override
  String get actionCenterTitle => 'การดำเนินการที่รอดำเนินการ';

  @override
  String get noPendingActions => 'ไม่มีการดำเนินการที่รอดำเนินการ';

  @override
  String get clarificationNeeded => 'C.O.L.O.R. ต้องการยืนยัน';

  @override
  String get clarificationTextHint => 'พิมพ์คำตอบสั้นๆ';

  @override
  String get clarificationTextRequired => 'เพิ่มคำตอบสั้นๆ ก่อน';

  @override
  String get clarificationAnswered => 'ตอบแล้ว';

  @override
  String clarificationAnswerPrefix(Object answer) {
    return 'คำตอบ: $answer';
  }

  @override
  String get answerSaved => 'บันทึกคำตอบแล้ว';

  @override
  String get clarificationOtherAnswer => 'ป้อนด้วยตนเอง';

  @override
  String get clarificationNotSure => 'ไม่แน่ใจ / ไม่ต้องการตอบ';

  @override
  String get yes => 'ใช่';

  @override
  String get no => 'ไม่';

  @override
  String get footprintMap => 'แผนที่รอยเท้า';

  @override
  String get waypointPlaces => 'สถานที่จุดแวะ';

  @override
  String get unknownPlace => 'สถานที่ที่ไม่รู้จัก';

  @override
  String get selectFromAlbum => 'เลือกจากอัลบั้ม';

  @override
  String get tellAiWhatHappened => 'บอก AI ว่าเกิดอะไรขึ้น...';

  @override
  String recordingWithDuration(Object duration) {
    return 'กำลังบันทึก: $duration';
  }

  @override
  String get playing => 'กำลังเล่น...';

  @override
  String get sendLabel => 'ส่ง';

  @override
  String attachedImagesMessage(Object count) {
    return 'ส่งรูปภาพ $count รูป';
  }

  @override
  String get noTaskData => 'ไม่มีข้อมูลงาน';

  @override
  String createdAtDate(Object date) {
    return 'สร้างเมื่อ: $date';
  }

  @override
  String updatedAtDate(Object date) {
    return 'อัปเดต: $date';
  }

  @override
  String durationLabel(Object duration) {
    return 'ระยะเวลา: $duration';
  }

  @override
  String retryCount(Object count) {
    return 'ลองใหม่: $count';
  }

  @override
  String get loadDetailFailedRetry =>
      'โหลดรายละเอียดล้มเหลว โปรดลองอีกครั้งในภายหลัง';

  @override
  String get loadFailed => 'โหลดล้มเหลว';

  @override
  String loadHistoryFailed(Object error) {
    return 'โหลดประวัติล้มเหลว: $error';
  }

  @override
  String get reload => 'โหลดใหม่';

  @override
  String get aiInsightDetail => 'รายละเอียดข้อมูลเชิงลึก';

  @override
  String relatedRecordsCount(Object count) {
    return 'บันทึกที่เกี่ยวข้อง ($count)';
  }

  @override
  String get noRelatedRecords => 'ไม่มีบันทึกที่เกี่ยวข้อง';

  @override
  String get useFingerprintToUnlock => 'ใช้ลายนิ้วมือเพื่อปลดล็อก';

  @override
  String get locked => 'ล็อกแล้ว';

  @override
  String get wrongPassword => 'รหัสผ่านผิด';

  @override
  String get enterPassword => 'ป้อนรหัสผ่าน';

  @override
  String get colorLocked => 'C.O.L.O.R. ถูกล็อก';

  @override
  String get calendarShortSun => 'อา.';

  @override
  String get calendarShortMon => 'จ.';

  @override
  String get calendarShortTue => 'อ.';

  @override
  String get calendarShortWed => 'พ.';

  @override
  String get calendarShortThu => 'พฤ.';

  @override
  String get calendarShortFri => 'ศ.';

  @override
  String get calendarShortSat => 'ส.';

  @override
  String noRecordsOnDate(Object date) {
    return 'ไม่มีบันทึกในวันที่ $date';
  }

  @override
  String get footprintPath => 'เส้นทางรอยเท้า';

  @override
  String get lifeCompositionTable => 'องค์ประกอบชีวิต';

  @override
  String get emotionReframe => 'ปรับมุมมองอารมณ์';

  @override
  String get chronicleOfThings => 'บันทึกเหตุการณ์';

  @override
  String get goalProgress => 'ความคืบหน้าเป้าหมาย';

  @override
  String get trendChart => 'แผนภูมิแนวโน้ม';

  @override
  String get comparisonChart => 'แผนภูมิเปรียบเทียบ';

  @override
  String get todayTimeFlow => 'การไหลของเวลาวันนี้';

  @override
  String get aiInputHint =>
      'ไม่ว่าจะเป็นความทรงจำหรือปัจจุบัน ฉันอยู่ที่นี่...';

  @override
  String get refreshSuperAgentStateTooltip => 'ล้างบริบท C.O.L.O.R. Agent';

  @override
  String get refreshSuperAgentStateTitle =>
      'ล้างบริบทประวัติ C.O.L.O.R. Agent?';

  @override
  String get refreshSuperAgentStateMessage =>
      'ประวัติแชทที่มองเห็นจะยังอยู่ แต่บริบท runtime ประวัติของ C.O.L.O.R. Agent จะถูกล้างและการตอบกลับในอนาคตจะเริ่มจากบริบทใหม่ ความทรงจำถาวร ไฟล์ฐานความรู้ บัตร และข้อมูลที่บันทึกอื่นๆ ไม่ได้รับผลกระทบ ใช้เมื่อ C.O.L.O.R. Agent ทำงานผิดปกติซ้ำๆ ดำเนินการต่อ?';

  @override
  String get refreshSuperAgentStateActiveRunMessage =>
      'รอจนกว่าข้อความ C.O.L.O.R. Agent ปัจจุบันจะเสร็จก่อนล้างบริบท';

  @override
  String get refreshSuperAgentStateSuccess => 'ล้างบริบท C.O.L.O.R. Agent แล้ว';

  @override
  String refreshSuperAgentStateFailed(Object error) {
    return 'ล้างบริบท C.O.L.O.R. Agent ล้มเหลว: $error';
  }

  @override
  String get nothingHere => 'ยังไม่มีอะไรที่นี่';

  @override
  String get nothingHereHint => 'แตะปุ่มด้านล่างเพื่อสร้างบัตรแรกของคุณ';

  @override
  String get activityDetail => 'รายละเอียดกิจกรรม';

  @override
  String get noAgentActivityYet => 'ยังไม่มีกิจกรรม agent';

  @override
  String get processingEllipsis => 'กำลังประมวลผล...';

  @override
  String get agentBackgroundTitle => 'C.O.L.O.R. Agent';

  @override
  String get agentBackgroundPausedTitle => 'C.O.L.O.R. Agent หยุดชั่วคราว';

  @override
  String get agentBackgroundNeedsAttentionTitle =>
      'C.O.L.O.R. Agent ต้องการความสนใจ';

  @override
  String get agentBackgroundStageIdle => 'ว่าง';

  @override
  String get agentBackgroundStageProcessing => 'กำลังประมวลผล';

  @override
  String get agentBackgroundStageQueued => 'อยู่ในคิว';

  @override
  String get agentBackgroundStageRetrying => 'กำลังรอลองใหม่';

  @override
  String get agentBackgroundStagePaused => 'หยุดชั่วคราว';

  @override
  String get agentBackgroundStageCompleted => 'เสร็จสิ้น';

  @override
  String get agentBackgroundStageNeedsAttention => 'ต้องการความสนใจ';

  @override
  String get agentBackgroundStageAnalyzingMedia => 'กำลังวิเคราะห์สื่อ';

  @override
  String get agentBackgroundStageGeneratingCard => 'กำลังสร้างบัตร';

  @override
  String get agentBackgroundStageUpdatingKnowledge => 'กำลังอัปเดตความรู้';

  @override
  String get agentBackgroundStagePreparingComment => 'กำลังเตรียมความคิดเห็น';

  @override
  String get agentBackgroundStageRoutingFollowUps => 'กำลังจัดการการติดตาม';

  @override
  String agentBackgroundTaskSummary(
      Object running, Object pending, Object retrying) {
    return 'กำลังทำงาน $running, รอดำเนินการ $pending, ลองใหม่ $retrying';
  }

  @override
  String agentBackgroundTaskDetail(Object count) {
    return 'กำลังประมวลผล $count งานในคิว';
  }

  @override
  String get agentBackgroundNoTasks => 'ไม่มีงานพื้นหลัง';

  @override
  String get agentBackgroundStarting => 'กำลังเริ่มการประมวลผล';

  @override
  String get agentBackgroundCompletedDetail =>
      'งานพื้นหลังทั้งหมดเสร็จสิ้นแล้ว';

  @override
  String get agentBackgroundFailedDetail =>
      'การประมวลผลหยุดลงเนื่องจากข้อผิดพลาด';

  @override
  String get agentBackgroundPausedDetail =>
      'การประมวลผลถูกหยุดชั่วคราวและจะดำเนินต่อในภายหลัง';

  @override
  String get agentBackgroundQueuedDetail => 'กำลังรอขั้นตอนการประมวลผลถัดไป';

  @override
  String get agentBackgroundRetryingDetail =>
      'ขั้นตอนปัจจุบันจะลองใหม่อัตโนมัติ';

  @override
  String get agentBackgroundAnalyzeMediaDetail =>
      'กำลังอ่านไฟล์แนบและบริบทในเครื่อง';

  @override
  String get agentBackgroundGeneratingCardDetail =>
      'กำลังแปลงบันทึกเป็นบัตรไทม์ไลน์';

  @override
  String get agentBackgroundUpdatingKnowledgeDetail =>
      'กำลังอัปเดตความรู้และความทรงจำในเครื่อง';

  @override
  String get agentBackgroundPreparingCommentDetail =>
      'กำลังเตรียมการตอบกลับของผู้ช่วย';

  @override
  String get agentBackgroundRoutingFollowUpsDetail =>
      'กำลังตรวจสอบการดำเนินการติดตามสำหรับบัตรนี้';

  @override
  String agentBackgroundPausedStatus(Object summary) {
    return 'หยุดชั่วคราว - $summary';
  }

  @override
  String agentBackgroundNeedsAttentionStatus(Object summary) {
    return 'ต้องการความสนใจ - $summary';
  }

  @override
  String get settings => 'การตั้งค่า';

  @override
  String get languageSettings => 'ภาษา';

  @override
  String get languageSettingsDesc => 'เปลี่ยนภาษาที่แสดงในแอป';

  @override
  String get noPendingActionsToast => 'ไม่มีการดำเนินการที่รอดำเนินการ';

  @override
  String get knowledgeNewDiscovery => 'การค้นพบความรู้ใหม่';

  @override
  String discoveredNewInsightsCount(Object count) {
    return 'พบข้อมูลเชิงลึกใหม่ $count รายการ';
  }

  @override
  String updatedExistingInsightsCount(Object count) {
    return 'อัปเดตข้อมูลเชิงลึกที่มีอยู่ $count รายการ';
  }

  @override
  String get sectionNewInsights => 'ข้อมูลเชิงลึกใหม่';

  @override
  String get sectionUpdatedInsights => 'ข้อมูลเชิงลึกที่อัปเดต';

  @override
  String get unnamedInsight => 'ข้อมูลเชิงลึกไม่มีชื่อ';

  @override
  String get copiedToClipboard => 'คัดลอกไปยังคลิปบอร์ดแล้ว';

  @override
  String get copy => 'คัดลอก';

  @override
  String get selectedLocation => 'ตำแหน่งที่เลือก';

  @override
  String get confirmLocationName => 'ยืนยันชื่อตำแหน่ง';

  @override
  String get confirmLocationNameHint =>
      'คุณสามารถแก้ไขชื่อได้ (พิกัดยังคงเดิม)';

  @override
  String get nameLabel => 'ชื่อ';

  @override
  String get inputPlaceNameHint => 'ป้อนชื่อสถานที่...';

  @override
  String currentCoordinates(Object lat, Object lng) {
    return 'พิกัด: $lat, $lng';
  }

  @override
  String get confirmLocation => 'ยืนยันตำแหน่ง';

  @override
  String get welcomeToColor => 'ยินดีต้อนรับสู่ C.O.L.O.R.';

  @override
  String get createUserIdToStart => 'สร้างโปรไฟล์ของคุณ';

  @override
  String get userIdLabel => 'ชื่อ / ชื่อเล่นของคุณ';

  @override
  String get userIdHint => 'ป้อนชื่อหรือชื่อเล่นของคุณ';

  @override
  String get pleaseEnterUserId => 'โปรดป้อนชื่อของคุณ';

  @override
  String get userIdMaxLength => 'ชื่อต้องไม่เกิน 50 ตัวอักษร';

  @override
  String get startUsing => 'ดำเนินการต่อ';

  @override
  String get userIdTip => 'จะใช้เพื่อปรับแต่งประสบการณ์ของคุณ';

  @override
  String get setupModelConfigTitle => 'ตั้งค่าโมเดล AI';

  @override
  String get setupModelConfigSubtitle =>
      'C.O.L.O.R. ต้องการโมเดล AI ระดับแนวหน้าเพื่อจัดระเบียบบันทึก วิเคราะห์รูปภาพ และสร้างข้อมูลเชิงลึก เลือกวิธีการเชื่อมต่อหนึ่งวิธี';

  @override
  String get setupModelConfigComplete => 'เสร็จสิ้นและไปต่อ';

  @override
  String get aiService => 'บริการโมเดล C.O.L.O.R.';

  @override
  String get aiModelHubTitle => 'โมเดลและบริการ AI';

  @override
  String get aiModelHubSubtitle =>
      'เลือกบริการอย่างเป็นทางการของ C.O.L.O.R. หรือนำผู้ให้บริการของคุณเองมาใช้ การกำหนดเส้นทางโมเดลขั้นสูงยังคงพร้อมใช้งานเมื่อคุณต้องการ';

  @override
  String get aiSetupCurrentStatusTitle => 'การตั้งค่าปัจจุบัน';

  @override
  String get aiSetupStatusNotConfiguredTitle => 'ยังไม่ได้กำหนดค่าบริการ AI';

  @override
  String get aiSetupStatusNotConfiguredDescription =>
      'เลือกวิธีการเชื่อมต่อหนึ่งวิธีเพื่อเปิดใช้งานการจัดระเบียบ AI สำหรับบันทึก สื่อ และข้อมูลเชิงลึก';

  @override
  String get aiSetupStatusColorTitle =>
      'ใช้บริการอย่างเป็นทางการของ C.O.L.O.R.';

  @override
  String get aiSetupStatusColorDescription =>
      'C.O.L.O.R. จะใช้การเชื่อมต่ออย่างเป็นทางการและข้อมูลรับรอง API ที่จัดการโดยบัญชี C.O.L.O.R. ของคุณ';

  @override
  String get aiSetupStatusCustomTitle => 'ใช้การตั้งค่าผู้ให้บริการแบบกำหนดเอง';

  @override
  String get aiSetupStatusCustomDescription =>
      'C.O.L.O.R. จะใช้ข้อมูลรับรองผู้ให้บริการและการเลือกบทบาทโมเดลที่คุณกำหนดค่า';

  @override
  String get aiSetupChooseConnectionTitle => 'เลือกวิธีการเชื่อมต่อ';

  @override
  String get aiSetupChooseConnectionDescription =>
      'เริ่มต้นด้วยวิธีที่ตรงกับวิธีที่คุณต้องการให้ C.O.L.O.R. เข้าถึงโมเดล AI';

  @override
  String get aiSetupOfficialRouteDescription =>
      'ลงชื่อเข้าใช้ C.O.L.O.R. เพื่อใช้บริการ AI อย่างเป็นทางการ';

  @override
  String get aiSetupCustomRouteDescription =>
      'เพิ่มผู้ให้บริการและ API Key ของคุณ';

  @override
  String get aiSetupCustomPageTitle => 'บริการ AI แบบกำหนดเอง';

  @override
  String get aiSetupCustomPageSubtitle =>
      'กำหนดค่าข้อมูลรับรองผู้ให้บริการก่อน จากนั้นเลือกโมเดลที่ C.O.L.O.R. ควรใช้';

  @override
  String get aiSetupProviderCredentialsTitle => 'ผู้ให้บริการและ API keys';

  @override
  String get aiSetupProviderCredentialsDescription =>
      'เพิ่มหรือแก้ไข OpenAI, Anthropic, DeepSeek, Gemini, OpenRouter, Ollama หรือผู้ให้บริการที่เข้ากันได้อื่น';

  @override
  String get modelRolesTitle => 'เลือกโมเดลหลัก';

  @override
  String get modelRolesDescription =>
      'Super Agent ใช้โมเดลเดียวสำหรับข้อความและรูปภาพ การแทนที่ agent ขั้นสูงยังมีด้านล่าง';

  @override
  String get textModelRoleTitle => 'โมเดลหลัก';

  @override
  String get textModelRoleDescription =>
      'Super Agent ใช้สำหรับข้อความ รูปภาพ บัตร ความรู้ ข้อมูลเชิงลึก แชท ความคิดเห็น และความทรงจำ';

  @override
  String get modelConnectionsTitle => 'ผู้ให้บริการโมเดลและ API keys';

  @override
  String get modelConnectionsDescription =>
      'เชื่อมต่อบริการอย่างเป็นทางการของ C.O.L.O.R. หรือเพิ่มข้อมูลรับรองผู้ให้บริการของคุณเอง';

  @override
  String get relatedAiCapabilitiesTitle => 'ความสามารถขั้นสูงและที่เกี่ยวข้อง';

  @override
  String get relatedAiCapabilitiesDescription =>
      'ปรับแต่งการกำหนด agent ผู้ให้บริการตำแหน่ง และพฤติกรรมการถอดเสียง';

  @override
  String get aiSetupServiceCapabilitiesTitle => 'ความสามารถของบริการ';

  @override
  String get aiSetupServiceCapabilitiesDescription =>
      'เลือกผู้ให้บริการที่ C.O.L.O.R. ใช้สำหรับความสามารถ AI ที่เกี่ยวข้อง เช่น การพูดและ reverse geocoding';

  @override
  String get aiSetupAdvancedCustomizationTitle => 'การกำหนดเส้นทางโมเดลขั้นสูง';

  @override
  String get aiSetupAdvancedCustomizationDescription =>
      'สำหรับผู้ใช้ขั้นสูงที่ต้องการให้แต่ละ agent ใช้ผู้ให้บริการหรือการกำหนดค่าโมเดลที่แตกต่างกัน';

  @override
  String get locationProviderSettings => 'ผู้ให้บริการตำแหน่ง';

  @override
  String get speechProviderSettings => 'การถอดเสียง';

  @override
  String get advancedAgentModelAssignments => 'การกำหนดโมเดลของ Agent';

  @override
  String get openAdvancedAgentModelAssignments => 'แทนที่ agent แต่ละตัว';

  @override
  String get noConfiguredModelOptions =>
      'เพิ่มผู้ให้บริการหรือ API key ก่อนเลือกบทบาทโมเดล';

  @override
  String get modelSlotUpdated => 'อัปเดตบทบาทโมเดลแล้ว';

  @override
  String get aiServiceColorRouteTitle => 'เชื่อมต่อผ่าน C.O.L.O.R.';

  @override
  String get aiServiceLongDescription =>
      'C.O.L.O.R. ใช้ระบบ multi-agent เพื่อจัดระเบียบบันทึกชีวิต บันทึกความรู้ และบริบททางสังคม ค้นหาข้อมูลเชิงลึกที่ลึกซึ้งยิ่งขึ้น และให้การเป็นเพื่อน AI ที่มีความทรงจำถาวร ข้อมูลของคุณจัดเก็บเป็น Markdown ข้อความธรรมดา รักษาอิสระและความสามารถในการพกพาของข้อมูล';

  @override
  String get aiServiceCustomApiRouteTitle => 'ฉันมี API key';

  @override
  String get aiServiceCustomModelDescription =>
      'เลือกตัวเลือกนี้ก่อนหากคุณมี API key จาก OpenAI, Anthropic, DeepSeek, Gemini หรือผู้ให้บริการอื่น';

  @override
  String get enableAiService => 'เชื่อมต่อด้วย C.O.L.O.R.';

  @override
  String get aiServiceReadyToast => 'เปิดการจัดระเบียบ AI แล้ว';

  @override
  String get aiServiceSettingsDescription =>
      'หากคุณไม่มี API key ให้ใช้บัญชี C.O.L.O.R. เพื่อเชื่อมต่อกับบริการโมเดลหลัก';

  @override
  String get advancedModelConfiguration => 'กำหนดค่า API key';

  @override
  String get skipForNow => 'ข้ามไปก่อน';

  @override
  String get clearAuth => 'ล้างการยืนยันตัวตน';

  @override
  String get authorizing => 'กำลังอนุญาต...';

  @override
  String authFailed(Object error) {
    return 'การยืนยันตัวตนล้มเหลว: $error';
  }

  @override
  String get authorized => 'อนุญาตแล้ว';

  @override
  String authorizedAs(Object email) {
    return 'อนุญาตในชื่อ $email';
  }

  @override
  String get authorizedSuccessfully => 'อนุญาตสำเร็จ';

  @override
  String get reAuthorize => 'อนุญาตอีกครั้ง';

  @override
  String get authorizeWithOpenAi => 'อนุญาตด้วย OpenAI';

  @override
  String get authorizeWithGoogle => 'อนุญาตด้วย Google';

  @override
  String get config => 'การกำหนดค่า';

  @override
  String get calendar => 'ปฏิทิน';

  @override
  String get reminders => 'การเตือนความจำ';

  @override
  String get writeToSystemFailed => 'เขียนไปยังระบบล้มเหลว';

  @override
  String permissionRequired(Object name) {
    return 'ต้องการสิทธิ์ $name';
  }

  @override
  String permissionRationale(Object name) {
    return 'โปรดอนุญาตให้แอปเข้าถึง $name ของคุณในการตั้งค่าเพื่อให้เราสร้างให้คุณได้';
  }

  @override
  String get goToSettings => 'ไปที่การตั้งค่า';

  @override
  String get unknownAction => 'การดำเนินการที่ไม่รู้จัก';

  @override
  String get discoveredCalendarEvent => 'กิจกรรมในปฏิทินรอการยืนยัน';

  @override
  String get discoveredReminder => 'การเตือนความจำรอการยืนยัน';

  @override
  String get addToCalendar => 'เพิ่มในปฏิทิน';

  @override
  String get addToReminders => 'เพิ่มในการเตือนความจำ';

  @override
  String get systemActionPendingExplanation =>
      'ยังไม่ได้เพิ่ม แตะด้านล่างเพื่อขอสิทธิ์และเพิ่มในอุปกรณ์ของคุณ';

  @override
  String addedToSuccess(Object target) {
    return 'เพิ่มใน $target สำเร็จแล้ว';
  }

  @override
  String get ignore => 'เพิกเฉย';

  @override
  String get confirmDelete => 'ยืนยันการลบ';

  @override
  String get confirmDeleteSessionMessage =>
      'ลบการสนทนานี้? การดำเนินการนี้ไม่สามารถยกเลิกได้';

  @override
  String get delete => 'ลบ';

  @override
  String get deleteSuccess => 'ลบสำเร็จ';

  @override
  String deleteFailed(Object error) {
    return 'ลบล้มเหลว: $error';
  }

  @override
  String daysAgo(Object count) {
    return '$count วันที่แล้ว';
  }

  @override
  String get chatHistory => 'ประวัติแชท';

  @override
  String get enterFullScreenTooltip => 'เข้าโหมดเต็มหน้าจอ';

  @override
  String get exitFullScreenTooltip => 'ออกจากโหมดเต็มหน้าจอ';

  @override
  String get noConversations => 'ไม่มีการสนทนา';

  @override
  String loadSessionListFailed(Object error) {
    return 'โหลดรายการเซสชันล้มเหลว: $error';
  }

  @override
  String yesterdayAt(Object time) {
    return 'เมื่อวาน $time';
  }

  @override
  String get newChat => 'แชทใหม่';

  @override
  String messageCount(Object count) {
    return '$count ข้อความ';
  }

  @override
  String get organize => 'จัดระเบียบ';

  @override
  String get pkmCategoryProject => 'Projects';

  @override
  String get pkmCategoryProjectSubtitle => 'ระยะสั้น · เป้าหมาย · กำหนดเวลา';

  @override
  String get pkmCategoryArea => 'Areas';

  @override
  String get pkmCategoryAreaSubtitle => 'ระยะยาว · ความรับผิดชอบ · มาตรฐาน';

  @override
  String get pkmCategoryResource => 'Resources';

  @override
  String get pkmCategoryResourceSubtitle => 'ความสนใจ · แรงบันดาลใจ · สำรอง';

  @override
  String get pkmCategoryArchive => 'Archives';

  @override
  String get pkmCategoryArchiveSubtitle => 'เสร็จแล้ว · ไม่ใช้งาน · อ้างอิง';

  @override
  String get recentChanges => 'การเปลี่ยนแปลงล่าสุด';

  @override
  String get noRecentChangesInThreeDays =>
      'ไม่มีการเปลี่ยนแปลงใน 3 วันที่ผ่านมา';

  @override
  String get unpinned => 'เลิกปักหมุดแล้ว';

  @override
  String get pinnedStyle => 'ปักหมุดสไตล์แล้ว';

  @override
  String operationFailed(Object error) {
    return 'ดำเนินการล้มเหลว: $error';
  }

  @override
  String get refreshingInsightData =>
      'กำลังรีเฟรชข้อมูลเชิงลึก อาจใช้เวลาสักครู่...';

  @override
  String refreshFailed(Object error) {
    return 'รีเฟรชล้มเหลว: $error';
  }

  @override
  String get sortUpdated => 'อัปเดตลำดับการจัดเรียงแล้ว';

  @override
  String sortSaveFailed(Object error) {
    return 'บันทึกการจัดเรียงล้มเหลว: $error';
  }

  @override
  String get insightCardDeleted => 'ลบบัตรข้อมูลเชิงลึกแล้ว';

  @override
  String deleteFailedShort(Object error) {
    return 'ลบล้มเหลว: $error';
  }

  @override
  String get knowledgeInsight => 'ข้อมูลเชิงลึกความรู้';

  @override
  String get completeSort => 'จัดเรียงเสร็จ';

  @override
  String get noKnowledgeInsight => 'ไม่มีข้อมูลเชิงลึกความรู้';

  @override
  String insightProcessingBacklogMessage(Object count) {
    return 'ยังมีงานพื้นหลัง $count งานกำลังประมวลผล';
  }

  @override
  String get insightUnavailableMessage =>
      'ข้อมูลเชิงลึกนี้ยังกำลังสร้างหรือถูกอัปเดต รีเฟรชข้อมูลเชิงลึกแล้วลองอีกครั้งในภายหลัง';

  @override
  String get artifactOpen => 'เปิด';

  @override
  String get updating => 'กำลังอัปเดต...';

  @override
  String get update => 'อัปเดต';

  @override
  String get enabled => 'เปิดใช้งาน';

  @override
  String get disabled => 'ปิดใช้งาน';

  @override
  String appLockCooldown(Object seconds) {
    return 'พยายามหลายครั้งเกินไป ลองอีกครั้งใน $seconds วินาที';
  }

  @override
  String get appLockOn => 'เปิดการล็อกแอป';

  @override
  String get appLockOff => 'ปิดการล็อกแอป';

  @override
  String get enableAppLockFirst => 'โปรดเปิดการล็อกแอปก่อน';

  @override
  String get enterFourDigitPassword => 'ป้อนรหัสผ่าน 4 หลัก';

  @override
  String get passwordSetAndLockOn => 'ตั้งรหัสผ่านและเปิดการล็อกแอปแล้ว';

  @override
  String get appLockSettings => 'การตั้งค่าการล็อกแอป';

  @override
  String get enableAppLock => 'เปิดการล็อกแอป';

  @override
  String get enableAppLockSubtitle => 'ต้องใส่รหัสผ่านเมื่อเปิดแอป';

  @override
  String get enableBiometrics => 'เปิดไบโอเมตริก';

  @override
  String get biometricsSubtitle => 'ใช้ Face ID หรือ Touch ID เพื่อปลดล็อก';

  @override
  String get changePassword => 'เปลี่ยนรหัสผ่าน';

  @override
  String get setFourDigitPassword => 'ตั้งรหัสผ่าน 4 หลัก';

  @override
  String get reenterPasswordToConfirm => 'ป้อนรหัสผ่านอีกครั้งเพื่อยืนยัน';

  @override
  String get passwordMismatch => 'รหัสผ่านไม่ตรงกัน โปรดลองอีกครั้ง';

  @override
  String confirmDeleteCharacter(Object name) {
    return 'ลบตัวละคร \"$name\"? การดำเนินการนี้ไม่สามารถยกเลิกได้';
  }

  @override
  String get configureAiCharacter => 'กำหนดค่าตัวละคร AI';

  @override
  String get addCharacter => 'เพิ่มตัวละคร';

  @override
  String get addCharacterSubtitle =>
      'เลือกตัวละคร AI เพื่อเข้าร่วมทีมข้อมูลเชิงลึกของคุณ พวกเขาจะวิเคราะห์ข้อมูลชีวิตของคุณจากมุมมองต่างๆ';

  @override
  String get noCharacters => 'ไม่มีตัวละคร';

  @override
  String loadCharacterFailed(Object error) {
    return 'โหลดตัวละครล้มเหลว: $error';
  }

  @override
  String get noTags => 'ไม่มีแท็ก';

  @override
  String get createSuccess => 'สร้างสำเร็จ';

  @override
  String get updateSuccess => 'อัปเดตสำเร็จ';

  @override
  String saveFailed(Object error) {
    return 'บันทึกล้มเหลว: $error';
  }

  @override
  String get newCharacter => 'ตัวละครใหม่';

  @override
  String get editCharacter => 'แก้ไขตัวละคร';

  @override
  String get save => 'บันทึก';

  @override
  String get characterName => 'ชื่อตัวละคร';

  @override
  String get characterNameHint => 'ตั้งชื่อให้ตัวละครของคุณ';

  @override
  String get pleaseEnterCharacterName => 'โปรดป้อนชื่อตัวละคร';

  @override
  String get tagsLabel => 'แท็ก';

  @override
  String get tagsHint =>
      'เช่น wisdom, recognition, macro\nแยกหลายแท็กด้วยเครื่องหมายจุลภาค';

  @override
  String get characterPersonaLabel => 'บุคลิกตัวละคร';

  @override
  String get characterPersonaHint =>
      'รวมบุคลิก คู่มือสไตล์ ตัวอย่างบทสนทนา ตัวกรองความรู้ ฯลฯ\nใช้ ## สำหรับหัวข้อส่วน';

  @override
  String get pleaseEnterCharacterPersona => 'โปรดป้อนบุคลิกตัวละคร';

  @override
  String permissionRequestError(Object error) {
    return 'ข้อผิดพลาดการขอสิทธิ์: $error';
  }

  @override
  String get permissionRequiredTitle => 'ต้องการสิทธิ์';

  @override
  String get permissionPermanentlyDeniedMessage =>
      'คุณปฏิเสธสิทธิ์นี้อย่างถาวรหรือระบบต้องการ โปรดเปิดใช้งานในการตั้งค่าระบบ';

  @override
  String get getting => 'กำลังดึง...';

  @override
  String get unauthorized => 'ไม่ได้รับอนุญาต';

  @override
  String get authorizedGoToSettings =>
      'อนุญาตแล้ว ไปที่การตั้งค่าระบบเพื่อเปลี่ยนแปลง';

  @override
  String get location => 'ตำแหน่ง';

  @override
  String get locationPermissionReason =>
      'สำหรับบันทึกสถานที่และฟีเจอร์ที่เกี่ยวกับตำแหน่ง';

  @override
  String get photos => 'รูปภาพ';

  @override
  String get photosPermissionReason =>
      'สำหรับเลือกรูปภาพ บันทึกรูปที่สร้าง ฯลฯ';

  @override
  String get camera => 'กล้อง';

  @override
  String get cameraPermissionReason => 'สำหรับถ่ายภาพและวิดีโอ';

  @override
  String get microphone => 'ไมโครโฟน';

  @override
  String get microphonePermissionReason => 'สำหรับการรู้จำเสียง การบันทึก ฯลฯ';

  @override
  String get calendarPermissionReason =>
      'สำหรับบันทึกตารางเวลาและอ่านกิจกรรมในปฏิทิน';

  @override
  String get remindersPermissionReason =>
      'สำหรับบันทึกและอ่านการเตือนความจำของคุณ';

  @override
  String get fitnessAndMotion => 'Fitness และการเคลื่อนไหว';

  @override
  String get fitnessPermissionReason =>
      'สำหรับบันทึกข้อมูลสุขภาพและการเคลื่อนไหว';

  @override
  String get notification => 'การแจ้งเตือน';

  @override
  String get notificationPermissionReason =>
      'สำหรับส่งตารางเวลาและการเตือนที่สำคัญ';

  @override
  String get colorAgentNotificationPermissionTitle =>
      'ให้ C.O.L.O.R. Agent ทำงานในพื้นหลัง';

  @override
  String get colorAgentNotificationPermissionMessage =>
      'C.O.L.O.R. Agent ทำงานในเครื่องของคุณ การแจ้งเตือนช่วยให้ C.O.L.O.R. แสดงความคืบหน้าและประมวลผลต่อหลังคุณออกจากแอปหรือปิดหน้าจอ หากปิดการแจ้งเตือน ให้เปิด C.O.L.O.R. ไว้ที่หน้าจอจนกว่างานจะเสร็จ';

  @override
  String get loadDetailFailedRetryShort =>
      'โหลดรายละเอียดล้มเหลว โปรดลองอีกครั้งในภายหลัง';

  @override
  String get total => 'รวม';

  @override
  String get estimatedCost => 'ค่าใช้จ่ายโดยประมาณ';

  @override
  String get byAgent => 'ตาม Agent';

  @override
  String get timeUpdated => 'อัปเดตเวลาแล้ว';

  @override
  String updateFailed(Object error) {
    return 'อัปเดตล้มเหลว: $error';
  }

  @override
  String get locationUpdated => 'อัปเดตตำแหน่งแล้ว';

  @override
  String get confirmDeleteCardMessage =>
      'ลบบัตรนี้? การดำเนินการนี้ไม่สามารถยกเลิกได้';

  @override
  String get cardDetailNotFound => 'ไม่พบรายละเอียดบัตร';

  @override
  String get saySomething => 'พูดอะไรสักอย่าง...';

  @override
  String get relatedMemories => 'ความทรงจำที่เกี่ยวข้อง';

  @override
  String get viewMore => 'ดูเพิ่มเติม';

  @override
  String get relatedRecords => 'บันทึกที่เกี่ยวข้อง';

  @override
  String get reply => 'ตอบกลับ';

  @override
  String get replySent => 'ส่งการตอบกลับแล้ว';

  @override
  String get insightTemplateGalleryTitle => 'เทมเพลตบัตรข้อมูลเชิงลึก';

  @override
  String get timelineTemplateGalleryTitle => 'เทมเพลตบัตรไทม์ไลน์';

  @override
  String get categoryTextual => 'ข้อความ';

  @override
  String get timelineFilterAll => 'ทั้งหมด';

  @override
  String get insights => 'ข้อมูลเชิงลึก';

  @override
  String get memoryTitle => 'ความทรงจำ';

  @override
  String get longTermProfile => 'โปรไฟล์ระยะยาว';

  @override
  String get recentBuffer => 'บัฟเฟอร์ล่าสุด';

  @override
  String errorLoadingMemory(Object error) {
    return 'โหลดความทรงจำผิดพลาด: $error';
  }

  @override
  String get agentConfiguration => 'การกำหนดค่า Agent';

  @override
  String get resetToDefaults => 'รีเซ็ตเป็นค่าเริ่มต้น';

  @override
  String get resetAllAgentConfigurationsTitle =>
      'รีเซ็ตการกำหนดค่า Agent ทั้งหมด';

  @override
  String get resetAllAgentConfigurationsMessage =>
      'คุณแน่ใจหรือไม่ว่าต้องการรีเซ็ตการกำหนดค่า agent ทั้งหมดเป็นค่าเริ่มต้น? การดำเนินการนี้ไม่สามารถยกเลิกได้';

  @override
  String get resetButton => 'รีเซ็ต';

  @override
  String loadDataFailed(Object error) {
    return 'โหลดข้อมูลล้มเหลว: $error';
  }

  @override
  String saveConfigFailed(Object error) {
    return 'บันทึกการกำหนดค่าล้มเหลว: $error';
  }

  @override
  String get selectLlmClient => 'เลือก LLM Client:';

  @override
  String get agentConfigurationsReset => 'รีเซ็ตการกำหนดค่า Agent แล้ว';

  @override
  String resetFailed(Object error) {
    return 'รีเซ็ตล้มเหลว: $error';
  }

  @override
  String get modelConfiguration => 'การกำหนดค่าโมเดล';

  @override
  String get resetAllConfigurationsTitle => 'รีเซ็ตการกำหนดค่าทั้งหมด';

  @override
  String get resetAllModelConfigurationsMessage =>
      'คุณแน่ใจหรือไม่ว่าต้องการรีเซ็ตการกำหนดค่าโมเดลทั้งหมดเป็นค่าเริ่มต้น? การดำเนินการนี้ไม่สามารถยกเลิกได้';

  @override
  String get modelConfigurationsReset => 'รีเซ็ตการกำหนดค่าโมเดลแล้ว';

  @override
  String get cannotDeleteDefaultConfiguration =>
      'ไม่สามารถลบการกำหนดค่าเริ่มต้น';

  @override
  String get cannotDeleteConfigurationTitle => 'ไม่สามารถลบการกำหนดค่า';

  @override
  String configUsedByAgentsMessage(Object agentList) {
    return 'การกำหนดค่านี้ถูกใช้โดย agent ต่อไปนี้:\n\n$agentList\n\nโปรดกำหนด agent เหล่านี้ใหม่ก่อนลบ';
  }

  @override
  String get ok => 'ตกลง';

  @override
  String get deleteConfigurationTitle => 'ลบการกำหนดค่า';

  @override
  String confirmDeleteConfigMessage(Object key) {
    return 'คุณแน่ใจหรือไม่ว่าต้องการลบ \"$key\"?';
  }

  @override
  String get defaultLabel => 'ค่าเริ่มต้น';

  @override
  String get setAsDefault => 'ตั้งเป็นค่าเริ่มต้น';

  @override
  String get invalidJsonInExtraField => 'JSON ไม่ถูกต้องในช่องเพิ่มเติม';

  @override
  String get keyAlreadyExists => 'มี key นี้อยู่แล้ว';

  @override
  String get resetConfigurationTitle => 'รีเซ็ตการกำหนดค่า';

  @override
  String get resetConfigurationMessage =>
      'รีเซ็ตการกำหนดค่านี้เป็นค่าเริ่มต้นเดิม? การเปลี่ยนแปลงปัจจุบันจะหายไป';

  @override
  String get configurationResetPressSave =>
      'รีเซ็ตการกำหนดค่าแล้ว กดบันทึกเพื่อใช้งาน';

  @override
  String get addConfiguration => 'เพิ่มการกำหนดค่า';

  @override
  String get editConfiguration => 'แก้ไขการกำหนดค่า';

  @override
  String get duplicateConfiguration => 'ทำสำเนาการกำหนดค่า';

  @override
  String get duplicate => 'ทำสำเนา';

  @override
  String get keyIdLabel => 'รหัสการกำหนดค่า';

  @override
  String get keyIdHelper => 'ตั้งชื่อการตั้งค่านี้ เช่น deepseek หรือ work-gpt';

  @override
  String get required => 'จำเป็น';

  @override
  String get clientLabel => 'ผู้ให้บริการโมเดล';

  @override
  String get providerGroupOpenAi => 'OpenAI';

  @override
  String get providerGroupAnthropic => 'Anthropic';

  @override
  String get providerGroupGoogle => 'Google';

  @override
  String get providerGroupOthers => 'ยอดนิยม';

  @override
  String get providerOpenAiApiKey => 'API Key';

  @override
  String get providerOpenAiResponses => 'API Key (Responses)';

  @override
  String get providerChatGptOauth => 'ChatGPT Pro/Plus';

  @override
  String get providerClaudeApiKey => 'API Key';

  @override
  String get providerBedrockSecret => 'Bedrock Secret';

  @override
  String get providerGemini => 'Gemini';

  @override
  String get providerGeminiOauth => 'Gemini (Google OAuth)';

  @override
  String get providerKimi => 'Kimi (Moonshot)';

  @override
  String get providerQwen => 'Aliyun';

  @override
  String get providerSeed => 'Volcengine';

  @override
  String get providerZhipu => 'Zhipu GLM';

  @override
  String get providerDeepSeek => 'DeepSeek';

  @override
  String get providerMinimax => 'MiniMax';

  @override
  String get providerOpenRouter => 'OpenRouter';

  @override
  String get providerOllama => 'Ollama (Local)';

  @override
  String get providerMimo => 'Xiaomi MIMO';

  @override
  String get providerColor => 'บริการพร็อกซี C.O.L.O.R.';

  @override
  String get providerCustom => 'Custom Model API';

  @override
  String get providerGroupCustom => 'Custom';

  @override
  String get customProviderBaseUrlHelper =>
      'OpenAI-compatible API endpoint, e.g. https://api.example.com/v1';

  @override
  String get customProviderBaseUrlInvalid => 'Enter a valid http(s) URL';

  @override
  String get colorSignIn => 'ลงชื่อเข้าใช้';

  @override
  String get colorCreateAccount => 'สร้างบัญชี';

  @override
  String get colorUsername => 'ชื่อผู้ใช้';

  @override
  String get colorPassword => 'รหัสผ่าน';

  @override
  String get colorCreateAccountLink => 'สร้างบัญชี';

  @override
  String get colorSignInLink => 'ลงชื่อเข้าใช้แทน';

  @override
  String get colorTopUp => 'เติมเงินเพื่อเริ่มใช้ C.O.L.O.R. AI';

  @override
  String get colorTopUpSuccess => 'เติมเงินสำเร็จ!';

  @override
  String get colorFillAllFields => 'โปรดกรอกทุกช่อง';

  @override
  String get colorUsernameTooShort => 'ชื่อผู้ใช้ต้องมีอย่างน้อย 6 ตัวอักษร';

  @override
  String get colorAuthFailed => 'การยืนยันตัวตนล้มเหลว';

  @override
  String get colorPaymentFailed => 'สร้างการชำระเงินล้มเหลว';

  @override
  String get colorLogout => 'ออกจากระบบ';

  @override
  String get colorTopUpButton => 'เติมเงิน';

  @override
  String get colorTopUpChooseAmount => 'เลือกจำนวน';

  @override
  String colorTopUpEstimatedRecords(Object range) {
    return 'ประมาณ $range บันทึก';
  }

  @override
  String get colorTopUpPlanStarter => 'เริ่มต้น';

  @override
  String get colorTopUpPlanEveryday => 'ใช้งานประจำ';

  @override
  String get colorTopUpPlanHighVolume => 'ปริมาณสูง';

  @override
  String get colorTopUpPlanCustom => 'เครดิตกำหนดเอง';

  @override
  String get colorTopUpPlanStarterSubtitle => 'เหมาะสำหรับลอง C.O.L.O.R. AI';

  @override
  String get colorTopUpPlanEverydaySubtitle =>
      'เหมาะสำหรับการจัดระเบียบเป็นประจำ';

  @override
  String get colorTopUpPlanHighVolumeSubtitle => 'เหมาะสำหรับชุดข้อมูลขนาดใหญ่';

  @override
  String get colorTopUpPlanCustomSubtitle => 'ป้อน USD 1-10,000';

  @override
  String get colorTopUpCustomEstimate => 'การประมาณการอิงตามจำนวนที่ป้อน';

  @override
  String get colorCustomAmount => 'จำนวนกำหนดเอง';

  @override
  String get colorViewHistory => 'ประวัติการใช้งาน';

  @override
  String colorBalanceLabel(Object amount) {
    return 'ยอดคงเหลือ: $amount';
  }

  @override
  String get colorConfirmPassword => 'ยืนยันรหัสผ่าน';

  @override
  String get colorPasswordMismatch => 'รหัสผ่านไม่ตรงกัน';

  @override
  String colorPayAmount(Object amount) {
    return 'เติม $amount';
  }

  @override
  String get modelIdLabel => 'โมเดล';

  @override
  String get modelIdHelper => 'เช่น gemini-3.1-pro-preview, gpt-4o';

  @override
  String get fetchingModels => 'กำลังดึงโมเดล...';

  @override
  String get fetchModelsButton => 'ดึงโมเดล';

  @override
  String get enterApiKeyFirst => 'ป้อน API Key ก่อนเพื่อดึงโมเดล';

  @override
  String get apiKeyLabel => 'API Key';

  @override
  String get baseUrlLabel => 'API endpoint';

  @override
  String get advancedSettings => 'การตั้งค่าขั้นสูง';

  @override
  String get testConnectionSuccess => 'การเชื่อมต่อสำเร็จ';

  @override
  String get testConnectionFailed => 'การเชื่อมต่อล้มเหลว';

  @override
  String get testTypeText => 'ข้อความ';

  @override
  String get testTypeVision => 'Vision';

  @override
  String get testButton => 'ทดสอบ';

  @override
  String get testing => 'กำลังทดสอบ...';

  @override
  String get proxyUrlOptional => 'Proxy URL (ไม่บังคับ)';

  @override
  String get proxyUrlHelper => 'เช่น http://127.0.0.1:7890';

  @override
  String get temperatureLabel => 'Temperature';

  @override
  String get topPLabel => 'Top P';

  @override
  String get maxTokensLabel => 'Max Tokens';

  @override
  String get extraParamsJson => 'พารามิเตอร์เพิ่มเติม (JSON)';

  @override
  String get invalidJson => 'JSON ไม่ถูกต้อง';

  @override
  String get warning => 'การตั้งค่าไม่สมบูรณ์';

  @override
  String get invalidConfigurationWarning =>
      'การกำหนดค่ายังไม่สมบูรณ์ (เช่น ขาด API Key หรือ Model ID) คุณยังบันทึกและกำหนดค่าภายหลังได้ ดำเนินการต่อ?';

  @override
  String invalidModelConfigDetailed(Object agentId, Object configKey) {
    return 'AI Agent \"$agentId\" ต้องการการกำหนดค่าโมเดลที่ถูกต้อง (key: \"$configKey\") เพื่อทำงาน โปรดตรวจสอบการตั้งค่าโมเดล';
  }

  @override
  String get invalidModelConfigPlain =>
      'คุณยังบันทึกต่อได้โดยไม่ใช้ AI เปิด AI เมื่อต้องการให้ช่วยจัดระเบียบและสรุปสิ่งที่บันทึก';

  @override
  String get keepRecording => 'บันทึกต่อ';

  @override
  String get turnOnAi => 'เปิด AI';

  @override
  String get discardChangesTitle => 'ออกจากหน้านี้?';

  @override
  String get discardChangesMessage =>
      'หากคุณทำการเปลี่ยนแปลง โปรดบันทึกก่อนออก';

  @override
  String get discardButton => 'ทิ้ง';

  @override
  String get chooseLanguage => 'เลือกภาษา';

  @override
  String get chooseAvatar => 'เลือกอวตาร';

  @override
  String get configureNow => 'กำหนดค่าตอนนี้';

  @override
  String get modelNotConfiguredBanner =>
      'ยังไม่ได้กำหนดค่าโมเดล AI ตั้งค่าเพื่อปลดล็อกฟีเจอร์ทั้งหมด';

  @override
  String get modelNotConfiguredSubmitHint => 'โปรดกำหนดค่าโมเดล AI ก่อนเผยแพร่';

  @override
  String get processingStatus => 'กำลังประมวลผล';

  @override
  String get waitingForNetworkStatus => 'กำลังรอเครือข่าย';

  @override
  String get failedStatus => 'ล้มเหลว';

  @override
  String get failureReason => 'สาเหตุที่ล้มเหลว';

  @override
  String get unknownError => 'เกิดข้อผิดพลาดที่ไม่ทราบสาเหตุ';

  @override
  String get enableFitness => 'เปิด Fitness';

  @override
  String get fitnessBannerMessage =>
      'อนุญาตการเข้าถึง Fitness เพื่อติดตามข้อมูลสุขภาพและกิจกรรมของคุณ';

  @override
  String get fitnessDismissTitle => 'ข้ามการเข้าถึง Fitness?';

  @override
  String get fitnessDismissMessage =>
      'หากไม่มีสิทธิ์ Fitness แอปจะไม่สามารถรวบรวมข้อมูลสุขภาพอัตโนมัติสำหรับข้อมูลเชิงลึกและการบันทึกอัตโนมัติ';

  @override
  String get skipAnyway => 'ข้ามต่อไป';

  @override
  String get proModelHint => 'โมเดลนี้ต้องการการสมัครสมาชิก ChatGPT Pro/Plus';

  @override
  String get searchKnowledgeBase => 'ค้นหาฐานความรู้...';

  @override
  String get searchKnowledgeHint => 'ป้อนคำสำคัญเพื่อค้นหาชื่อไฟล์หรือเนื้อหา';

  @override
  String noSearchResults(Object query) {
    return 'ไม่พบผลลัพธ์สำหรับ \"$query\"';
  }

  @override
  String get onlyMarkdownPreview => 'รองรับเฉพาะการแสดงตัวอย่าง Markdown';

  @override
  String get backupAndRestore => 'สำรองและกู้คืน';

  @override
  String get createBackup => 'สร้างการสำรองข้อมูล';

  @override
  String get restoreBackup => 'กู้คืนการสำรองข้อมูล';

  @override
  String get backupDescription =>
      'รวมข้อมูลทั้งหมดของคุณ (บัตร ฐานความรู้ ข้อมูลเชิงลึก การตั้งค่า) เป็นไฟล์ .color บันทึกไว้ใน iCloud Drive, Google Drive หรือตำแหน่งใดก็ได้ผ่านแผ่นแชร์';

  @override
  String get restoreDescription =>
      'เลือกไฟล์สำรอง .color เพื่อกู้คืนข้อมูลทั้งหมด การดำเนินการนี้จะเขียนทับข้อมูลปัจจุบัน';

  @override
  String get selectBackupFile => 'เลือกไฟล์สำรอง';

  @override
  String get estimatedSize => 'ขนาดโดยประมาณ';

  @override
  String get backupComplete => 'สร้างการสำรองข้อมูลแล้ว';

  @override
  String backupFailed(Object error) {
    return 'การสำรองข้อมูลล้มเหลว: $error';
  }

  @override
  String get confirmRestore => 'ยืนยันการกู้คืน';

  @override
  String get confirmRestoreMessage =>
      'การกู้คืนจะเขียนทับข้อมูลปัจจุบันทั้งหมด รวมถึงบัตร ฐานความรู้ ข้อมูลเชิงลึก และการตั้งค่า การดำเนินการนี้ไม่สามารถยกเลิกได้ ดำเนินการต่อ?';

  @override
  String get restoreComplete => 'กู้คืนเสร็จสิ้น';

  @override
  String get restoreAppliedHint => 'กู้คืนและโหลดข้อมูลใหม่แล้ว';

  @override
  String get restoreRestartHint =>
      'กู้คืนข้อมูลแล้ว โปรดเริ่มแอปใหม่เพื่อให้การเปลี่ยนแปลงทั้งหมดมีผล';

  @override
  String restoreFailed(Object error) {
    return 'กู้คืนล้มเหลว: $error';
  }

  @override
  String get invalidBackupFile => 'ไฟล์สำรองไม่ถูกต้อง โปรดเลือกไฟล์ .color';

  @override
  String get automaticBackup => 'การสำรองข้อมูลอัตโนมัติ';

  @override
  String get autoBackupDescription =>
      'เมื่อเปิดใช้งาน C.O.L.O.R. จะสร้างสแนปช็อตในเครื่องได้มากที่สุดหนึ่งครั้งต่อวันหลังเริ่มต้นหรือเมื่อกลับมาที่หน้าจอหน้า';

  @override
  String get backupSensitiveSettingsHint =>
      'API key โทเค็นลงชื่อเข้าใช้ และการล็อกแอปจะไม่ถูกรวมไว้โดยค่าเริ่มต้น';

  @override
  String get backupIncludeAiConfigTitle => 'รวมการตั้งค่า AI ไว้ในข้อมูลสำรอง';

  @override
  String get backupIncludeAiConfigSubtitle =>
      'เมื่อเปิด การตั้งค่าโมเดลและ API key จะถูกเขียนลงในข้อมูลสำรองแบบข้อความธรรมดาและกู้คืนมาพร้อมกัน เก็บข้อมูลสำรองไว้ในที่ที่คุณไว้วางใจ';

  @override
  String get backupLocation => 'ตำแหน่ง';

  @override
  String get backupLocationDetails => 'รายละเอียดตำแหน่ง';

  @override
  String get backupLocationSummary => 'แสดงในแอป';

  @override
  String get backupLocationFullPath => 'เส้นทางเต็ม';

  @override
  String get backupLocationUri => 'Folder access URI';

  @override
  String get copyBackupLocationPath => 'คัดลอกเส้นทาง';

  @override
  String get backupLocationCopied => 'คัดลอกตำแหน่งการสำรองข้อมูลแล้ว';

  @override
  String androidBackupLocationSelected(Object folderName) {
    return 'โฟลเดอร์ที่เลือก: $folderName';
  }

  @override
  String get iosICloudBackupLocation => 'iCloud Drive > C.O.L.O.R. > Backups';

  @override
  String get iosAppDocumentsBackupLocation =>
      'Files > On My iPhone > C.O.L.O.R. > Backups';

  @override
  String get autoBackupStatus => 'สถานะ';

  @override
  String get noAutoBackupYet => 'ยังไม่มีการสำรองอัตโนมัติ';

  @override
  String lastBackupAt(Object time) {
    return 'สำรองล่าสุด: $time';
  }

  @override
  String get autoBackupRetention => 'การเก็บรักษา';

  @override
  String autoBackupRetentionDays(Object days) {
    return '$days วัน';
  }

  @override
  String get autoBackupRetentionForever => 'เก็บไว้ตลอดไป';

  @override
  String get autoBackupMaxSize => 'ขีดจำกัดพื้นที่จัดเก็บ';

  @override
  String autoBackupRetentionLimitHint(Object size) {
    return 'การล้างอัตโนมัติจะเก็บสแนปช็อตอัตโนมัติไว้ต่ำกว่า $size สแนปช็อตความปลอดภัยและการส่งออกด้วยตนเองจะเก็บแยกต่างหาก';
  }

  @override
  String get createSnapshotNow => 'สำรองตอนนี้';

  @override
  String get backupLocationMenu => 'เปลี่ยนตำแหน่ง';

  @override
  String get defaultBackupLocation => 'โฟลเดอร์สำรองข้อมูลเริ่มต้น';

  @override
  String get defaultBackupLocationAndroidDesc =>
      'ใช้โฟลเดอร์ไฟล์ภายนอกเฉพาะแอปของ C.O.L.O.R. ไม่ต้องขอสิทธิ์พื้นที่จัดเก็บ';

  @override
  String get chooseBackupLocation => 'เลือกโฟลเดอร์สำรองข้อมูล';

  @override
  String get chooseBackupLocationAndroidDesc =>
      'เลือกโฟลเดอร์ด้วยตัวเลือกระบบของ Android และให้สิทธิ์การเข้าถึงถาวรแก่ C.O.L.O.R.';

  @override
  String get storedBackups => 'การสำรองที่เก็บไว้';

  @override
  String get noStoredBackups => 'การสำรองอัตโนมัติจะปรากฏที่นี่หลังสแนปช็อตแรก';

  @override
  String get backupTypeAutoSnapshot => 'สแนปช็อตอัตโนมัติ';

  @override
  String get backupTypeSafetySnapshot => 'สแนปช็อตความปลอดภัย';

  @override
  String get backupTypeManualBackup => 'การสำรองข้อมูลด้วยตนเอง';

  @override
  String get refresh => 'รีเฟรช';

  @override
  String get restoreThisBackup => 'กู้คืนการสำรองข้อมูลนี้';

  @override
  String get deleteThisBackup => 'ลบการสำรองข้อมูลนี้';

  @override
  String get confirmDeleteBackup => 'ลบการสำรองข้อมูล?';

  @override
  String confirmDeleteBackupMessage(Object fileName) {
    return 'ลบ $fileName? การดำเนินการนี้จะลบไฟล์สำรองที่เก็บไว้และไม่สามารถยกเลิกได้';
  }

  @override
  String backupDeleted(Object fileName) {
    return 'ลบการสำรองข้อมูลแล้ว: $fileName';
  }

  @override
  String backupDeleteFailed(Object error) {
    return 'ไม่สามารถลบการสำรองข้อมูล: $error';
  }

  @override
  String get creatingSafetySnapshot => 'กำลังสร้างสแนปช็อตความปลอดภัย...';

  @override
  String autoBackupCreated(Object fileName) {
    return 'สร้างสแนปช็อตแล้ว: $fileName';
  }

  @override
  String backupLocationFailed(Object error) {
    return 'ไม่สามารถอัปเดตตำแหน่งการสำรองข้อมูล: $error';
  }

  @override
  String get backupImportCreatedAt => 'สร้างเมื่อ';

  @override
  String get backupImportSourceVersion => 'เวอร์ชันต้นทาง';

  @override
  String get backupImportFlavor => 'Build';

  @override
  String get backupLegacyFormat => 'การสำรองข้อมูลแบบเก่า (ไม่มี manifest)';

  @override
  String get restoreInProgress => 'กำลังกู้คืนการสำรองข้อมูล...';

  @override
  String get dataStorage => 'การจัดเก็บข้อมูล';

  @override
  String get dataStorageDescriptionAndroid =>
      'เลือกโฟลเดอร์กำหนดเองเพื่อเก็บพื้นที่ทำงาน ข้อมูลจะคงอยู่เมื่อติดตั้งแอปใหม่';

  @override
  String get dataStorageDescriptionIOS =>
      'เปิด iCloud เพื่อซิงค์พื้นที่ทำงานข้ามอุปกรณ์และเก็บข้อมูลเมื่อติดตั้งแอปใหม่';

  @override
  String get storageLocationApp => 'พื้นที่จัดเก็บในแอป';

  @override
  String get storageLocationAppDesc =>
      'ข้อมูลจัดเก็บในแอปและจะถูกลบเมื่อถอนการติดตั้ง';

  @override
  String get storageLocationCustom =>
      'พื้นที่จัดเก็บอุปกรณ์ (โฟลเดอร์กำหนดเอง)';

  @override
  String get storageLocationCustomDesc =>
      'จัดเก็บข้อมูลในโฟลเดอร์ที่คุณเลือก ข้อมูลคงอยู่หลังติดตั้งใหม่หากโฟลเดอร์ยังอยู่';

  @override
  String get storageLocationICloud => 'จัดเก็บใน iCloud';

  @override
  String get storageLocationICloudDesc =>
      'ซิงค์พื้นที่ทำงานข้ามอุปกรณ์ Apple ข้อมูลยังอยู่หลังติดตั้งใหม่';

  @override
  String storageLocationCurrent(Object location) {
    return 'ปัจจุบัน: $location';
  }

  @override
  String get icloudRequiresCapability =>
      'ลงชื่อเข้าใช้ iCloud และเปิด iCloud Drive เพื่อใช้พื้นที่จัดเก็บ iCloud';

  @override
  String get loadingFromICloud => 'กำลังกู้คืนข้อมูลจาก iCloud…';

  @override
  String get switchingToICloud => 'กำลังสลับไปยังพื้นที่จัดเก็บ iCloud…';

  @override
  String get switchingStorage => 'กำลังสลับพื้นที่จัดเก็บ…';

  @override
  String get customFolderAccessDenied =>
      'ไม่สามารถอ่านหรือเขียนโฟลเดอร์นี้ โปรดให้สิทธิ์พื้นที่จัดเก็บหรือเลือกตำแหน่งอื่น';

  @override
  String get configured => 'กำหนดค่าแล้ว';

  @override
  String get apiKeyNotSet => 'ยังไม่ได้ตั้งค่า API Key — แตะเพื่อกำหนดค่า';

  @override
  String get bottomNavTimeline => 'ไทม์ไลน์';

  @override
  String get bottomNavLibrary => 'คลัง';

  @override
  String get aiGeneratedLabel => 'สร้างโดย AI';

  @override
  String sourceTraceWithCount(Object count) {
    return 'ติดตามแหล่งที่มา ($count)';
  }

  @override
  String get deleteAccount => 'ลบบัญชี';

  @override
  String get deleteAccountDesc =>
      'ลบข้อมูลในเครื่องทั้งหมดอย่างถาวรและรีเซ็ตแอป';

  @override
  String get deleteAccountConfirmTitle => 'ลบบัญชี?';

  @override
  String get deleteAccountConfirmMessage =>
      'การดำเนินการนี้จะลบข้อมูลทั้งหมดของคุณอย่างถาวร รวมถึงบัตรไทม์ไลน์ ฐานความรู้ การบันทึก และการตั้งค่า ไม่สามารถยกเลิกได้';

  @override
  String deleteAccountTypeName(Object name) {
    return 'พิมพ์ \"$name\" เพื่อยืนยัน';
  }

  @override
  String get deleteAccountTypeHint => 'ป้อนชื่อผู้ใช้เพื่อยืนยัน';

  @override
  String get llmConsentTitle => 'ความยินยอมในการแชร์ข้อมูล';

  @override
  String llmConsentMessage(Object provider) {
    return 'เพื่อเปิดใช้งานฟีเจอร์ AI C.O.L.O.R. ต้องส่งข้อมูลของคุณไปยัง $provider เพื่อประมวลผล รวมถึง:\n\n• ข้อความที่คุณป้อน (บันทึก การถอดเสียง)\n• ข้อมูลเมตาของรูปภาพและข้อความที่สกัด (OCR)\n• สรุปสุขภาพและฟิตเนส\n• เนื้อหาบัตรไทม์ไลน์\n\nข้อมูลของคุณถูกส่งตรงจากอุปกรณ์ไปยัง $provider C.O.L.O.R. ไม่เก็บหรือส่งต่อข้อมูลผ่านเซิร์ฟเวอร์อื่น\n\nโปรดอ่านนโยบายความเป็นส่วนตัวของ $provider เกี่ยวกับการจัดการข้อมูลของคุณ\n\nคุณยอมรับที่จะส่งข้อมูลไปยัง $provider เพื่อประมวลผล AI หรือไม่?';
  }

  @override
  String get llmConsentAgree => 'ยอมรับ';

  @override
  String get llmConsentDecline => 'ปฏิเสธ';

  @override
  String get customAgents => 'Agent แบบกำหนดเอง';

  @override
  String get noCustomAgents => 'ยังไม่ได้กำหนด agent แบบกำหนดเอง';

  @override
  String get deleteAgent => 'ลบ Agent';

  @override
  String deleteAgentConfirm(Object name) {
    return 'ลบ agent แบบกำหนดเอง \"$name\"?';
  }

  @override
  String get deleted => 'ลบแล้ว';

  @override
  String get saved => 'บันทึกแล้ว';

  @override
  String get newAgent => 'Agent ใหม่';

  @override
  String get editAgent => 'แก้ไข Agent';

  @override
  String get agentName => 'ชื่อ Agent';

  @override
  String get agentNameHint => 'my-custom-agent';

  @override
  String get agentNameRequired => 'จำเป็น';

  @override
  String get agentNameInvalid => 'ใช้ได้เฉพาะตัวอักษร ตัวเลข และขีดกลาง';

  @override
  String get agentNameExists => 'ชื่อนี้มีอยู่แล้ว';

  @override
  String get hostAgentType => 'ประเภท Host Agent';

  @override
  String get skillDirectory => 'ไดเรกทอรี Skill';

  @override
  String get skillDirInvalid =>
      'ต้องเป็นเส้นทางสัมพัทธ์ (ไม่มี / หรือ .. นำหน้า)';

  @override
  String get workingDirectory => 'ไดเรกทอรีทำงาน (ไม่บังคับ)';

  @override
  String get workingDirectoryHint =>
      'เว้นว่างเพื่อใช้ค่าเริ่มต้นของพื้นที่ทำงาน';

  @override
  String get llmConfig => 'การกำหนดค่า LLM';

  @override
  String get eventType => 'ประเภทกิจกรรม';

  @override
  String get executionMode => 'โหมดการทำงาน';

  @override
  String get executionModeAsync => 'อะซิงโครนัส';

  @override
  String get executionModeSync => 'ซิงโครนัส';

  @override
  String get dependsOn => 'ขึ้นกับ';

  @override
  String get dependsOnHint => 'เลือกการพึ่งพา';

  @override
  String get priority => 'ลำดับความสำคัญ';

  @override
  String get maxRetries => 'จำนวนลองใหม่สูงสุด';

  @override
  String get systemPromptLabel => 'System Prompt (ไม่บังคับ)';

  @override
  String get systemPromptHint =>
      'คำสั่งเพิ่มเติมที่ต่อท้าย prompt ของ host agent';

  @override
  String get eventSerializer => 'Event Serializer';

  @override
  String get eventSerializerDefault => 'ค่าเริ่มต้น (XML)';

  @override
  String get enabledLabel => 'เปิดใช้งาน';

  @override
  String get skillsManagement => 'การจัดการ Skills';

  @override
  String get skillsManagementEmpty => 'ยังไม่มี skill';

  @override
  String get downloadSkill => 'ดาวน์โหลด Skill';

  @override
  String get downloadFile => 'ดาวน์โหลดไฟล์';

  @override
  String get downloading => 'กำลังดาวน์โหลด...';

  @override
  String get downloadSuccess => 'ดาวน์โหลด Skill สำเร็จ';

  @override
  String downloadFailed(Object error) {
    return 'ดาวน์โหลดล้มเหลว: $error';
  }

  @override
  String get deleteConfirm => 'ยืนยันการลบ';

  @override
  String deleteConfirmMessage(String name) {
    return 'คุณแน่ใจหรือไม่ว่าต้องการลบ \"$name\"?';
  }

  @override
  String get invalidUrl => 'โปรดป้อน URL ที่ถูกต้อง';

  @override
  String get urlHint => 'https://example.com/skill.zip';

  @override
  String get newFolder => 'โฟลเดอร์ใหม่';

  @override
  String get newFile => 'ไฟล์ใหม่';

  @override
  String get folderName => 'ชื่อโฟลเดอร์';

  @override
  String get fileName => 'ชื่อไฟล์';

  @override
  String get nameRequired => 'ต้องระบุชื่อ';

  @override
  String get nameInvalid => 'ชื่อต้องไม่มี / หรือ ..';

  @override
  String createFailed(Object error) {
    return 'สร้างล้มเหลว: $error';
  }

  @override
  String get fileContent => 'เนื้อหาไฟล์';

  @override
  String get saveSuccess => 'บันทึกสำเร็จ';

  @override
  String downloadToCurrentDir(String dir) {
    return 'ไฟล์ ZIP จะถูกแตกไปยังไดเรกทอรีปัจจุบัน: $dir';
  }

  @override
  String get privacyPolicy => 'นโยบายความเป็นส่วนตัว';

  @override
  String get privacyPolicyDesc => 'C.O.L.O.R. จัดการข้อมูลของคุณอย่างไร';

  @override
  String get llmAuthError =>
      'การยืนยันตัวตน API ล้มเหลว โปรดตรวจสอบการกำหนดค่า LLM ในการตั้งค่า';

  @override
  String get llmBadRequestError =>
      'คำขอถูกปฏิเสธโดยผู้ให้บริการ LLM รูปแบบข้อมูลอาจไม่รองรับโดยโมเดลปัจจุบัน';

  @override
  String get llmRateLimitError =>
      'เกินขีดจำกัดอัตรา API โปรดลองอีกครั้งในภายหลัง';

  @override
  String get llmServerError =>
      'บริการ LLM ไม่พร้อมใช้งานชั่วคราว โปรดลองอีกครั้งในภายหลัง';

  @override
  String get llmNetworkError =>
      'การเชื่อมต่อเครือข่ายล้มเหลว โปรดตรวจสอบการเชื่อมต่ออินเทอร์เน็ต';

  @override
  String get llmUnknownError =>
      'เกิดข้อผิดพลาดที่ไม่คาดคิดขณะประมวลผลเนื้อหาของคุณ';

  @override
  String get llmErrorDialogTitle => 'ประมวลผลล้มเหลว';

  @override
  String get goToModelConfig => 'ไปที่การตั้งค่า';

  @override
  String get speechModelDownloadTitle => 'ดาวน์โหลดโมเดลเสียงพูด';

  @override
  String speechModelDownloadDesc(Object sizeMB) {
    return 'ต้องดาวน์โหลดโมเดลครั้งเดียว (~${sizeMB}MB)\n\nเมื่อดาวน์โหลดแล้ว การถอดเสียงจะทำงานทั้งหมดในเครื่อง';
  }

  @override
  String get speechModelStartDownload => 'เริ่มดาวน์โหลด';

  @override
  String get speechModelChooseSource => 'เลือกแหล่งดาวน์โหลด:';

  @override
  String get speechModelChinaMirror => '🇨🇳 China Mirror (เร็วกว่าในจีน)';

  @override
  String get speechModelGithub => '🌐 GitHub (ทั่วโลก)';

  @override
  String get speechModelDownloading => 'กำลังดาวน์โหลดโมเดล...';

  @override
  String get speechModelConnecting => 'กำลังเชื่อมต่อ...';

  @override
  String get deleteSpeechModel => 'ลบโมเดลเสียงพูด';

  @override
  String get confirmDeleteSpeechModelMessage =>
      'ลบไฟล์โมเดลการรู้จำเสียงพูดในเครื่องที่ดาวน์โหลดแล้ว? จะดาวน์โหลดอีกครั้งเมื่อใช้ speech-to-text ในเครื่องครั้งถัดไป';

  @override
  String get speechModelDeletedSuccess => 'ลบไฟล์โมเดลเสียงพูดแล้ว';

  @override
  String get speechModelNotDownloaded => 'ไม่พบไฟล์โมเดลเสียงพูดที่ดาวน์โหลด';

  @override
  String speechModelDeleteFailed(Object error) {
    return 'ลบไฟล์โมเดลเสียงพูดล้มเหลว: $error';
  }

  @override
  String get speechNoResult => 'ไม่ตรวจพบเสียงพูด';

  @override
  String get useLocalSpeechToTextTitle => 'ใช้ speech to text ในเครื่อง';

  @override
  String get useLocalSpeechToTextDesc =>
      'เมื่อเปิดใช้งาน เสียงจะถอดในเครื่องก่อนส่ง — มีประโยชน์สำหรับโมเดลที่ไม่รองรับการป้อนเสียง เมื่อปิด จะส่งเสียงต้นฉบับตรงไปยังโมเดล';

  @override
  String get localSpeechModelTitle => 'โมเดลเสียง';

  @override
  String get localSpeechModelSenseVoice => 'SenseVoice';

  @override
  String get localSpeechModelWhisper => 'หลายภาษา';

  @override
  String get localSpeechLanguageTitle => 'ภาษาที่พูด';

  @override
  String get localSpeechLanguageAuto => 'อัตโนมัติ';

  @override
  String get localSpeechLanguageUnsupported =>
      'โมเดลในเครื่องนี้ไม่ครอบคลุมภาษานั้น หลายภาษารวมเยอรมันและภาษายุโรปอื่น SenseVoice ครอบคลุมจีน อังกฤษ ญี่ปุ่น เกาหลี และกวางตุ้ง';

  @override
  String get analyzeVocalToneTitle => 'วิเคราะห์น้ำเสียง';

  @override
  String get analyzeVocalToneDesc =>
      'ค่าเริ่มต้นปิด เมื่อเปิด จะมีข้อความสั้นเรื่องอารมณ์และพลังในฉบับร่างเสียงก่อนส่ง โมเดลในเครื่องอยู่บนเครื่อง เสียงจะไปยังโมเดลที่ตั้งไว้ก็ต่อเมื่อโมเดลในเครื่องไม่มีเครื่องหมายน้ำเสียง';

  @override
  String vocalToneLine(String mood, String energy) {
    return 'น้ำเสียง: $mood, $energy.';
  }

  @override
  String get vocalToneMoodHappy => 'ดีใจ';

  @override
  String get vocalToneMoodSad => 'เศร้า';

  @override
  String get vocalToneMoodAngry => 'โกรธ';

  @override
  String get vocalToneMoodCalm => 'สงบ';

  @override
  String get vocalToneMoodTense => 'ตึงเครียด';

  @override
  String get vocalToneMoodDispleased => 'ไม่พอใจ';

  @override
  String get vocalToneMoodSurprised => 'ประหลาดใจ';

  @override
  String get vocalToneMoodLaughter => 'หัวเราะ';

  @override
  String get vocalToneMoodCrying => 'ร้องไห้';

  @override
  String get vocalToneEnergyLow => 'พลังต่ำ';

  @override
  String get vocalToneEnergySteady => 'พลังสม่ำเสมอ';

  @override
  String get vocalToneEnergyHigh => 'พลังสูง';

  @override
  String get pendingAiProcessingHint => 'ตั้งค่าโมเดล AI เพื่อประมวลผล';

  @override
  String get visionBadge => 'Vision';

  @override
  String get notMultimodalHint =>
      'C.O.L.O.R. พึ่งพาความสามารถโมเดลมัลติโมดัลสำหรับการวิเคราะห์สื่อ หากบันทึกของคุณมีรูปภาพ โปรดตรวจสอบว่าโมเดลที่กำหนดรองรับการป้อนรูปภาพ';

  @override
  String get defaultModelPrefix => 'ค่าเริ่มต้น';

  @override
  String get recommendedBadge => 'แนะนำ';

  @override
  String get readOnlyBadge => 'CHAT';

  @override
  String get switchCompanion => 'สลับคู่หู';

  @override
  String get personaChatInputHint => 'พิมพ์ข้อความ...';

  @override
  String get today => 'วันนี้';

  @override
  String get tomorrow => 'พรุ่งนี้';

  @override
  String get yesterday => 'เมื่อวาน';

  @override
  String get showInsightTextTitle => 'แสดงความคิดเห็นข้อมูลเชิงลึก C.O.L.O.R.';

  @override
  String get showInsightTextDesc =>
      'แสดงข้อมูลเชิงลึก C.O.L.O.R. เป็นความคิดเห็นปักหมุดในส่วนความคิดเห็นรายละเอียดบัตรหรือไม่';

  @override
  String get enableCharacterAutonomyTitle =>
      'การรับรู้และการเริ่มติดต่อของตัวละคร';

  @override
  String get enableCharacterAutonomyDesc =>
      'อนุญาตให้เพื่อนคู่ใจจดจำบันทึกใหม่ในเบื้องหลังและตัดสินใจว่าจะส่งข้อความถึงคุณเมื่อใด';

  @override
  String get enableCharacterCommentTitle => 'ความคิดเห็นอัตโนมัติของตัวละคร';

  @override
  String get enableCharacterCommentDesc =>
      'ตัวละครจะแสดงความคิดเห็นอัตโนมัติเมื่อมีบันทึกใหม่';

  @override
  String get maxCommentCharactersTitle => 'ตัวอักษรความคิดเห็นสูงสุด';

  @override
  String get maxCommentCharactersDesc =>
      'จำนวนตัวอักษรสูงสุดที่แสดงความคิดเห็นในแต่ละบันทึก';

  @override
  String replyTo(String name) {
    return 'ตอบกลับ $name';
  }

  @override
  String get cdnSignalsComments => 'ได้รับการตอบกลับใหม่';

  @override
  String get cdnSignalsInsight => 'สร้างข้อมูลเชิงลึกใหม่แล้ว';

  @override
  String get cdnSignalsBoth => 'การตอบกลับและข้อมูลเชิงลึกใหม่';

  @override
  String get untitledCard => 'บัตรไม่มีชื่อ';

  @override
  String get locationContextTitle => 'บริบทตำแหน่ง';

  @override
  String get locationContextDescription =>
      'บริบทเมืองและย่านปัจจุบันสำหรับแชท agent';

  @override
  String get locationContextAttachTitle => 'แนบตำแหน่งปัจจุบันในแชท';

  @override
  String get locationContextAttachDesc =>
      'ใช้ GPS ของอุปกรณ์และ reverse geocoding เพื่อให้บริบทเมือง เขต และย่านแก่ agent';

  @override
  String get reverseGeocodingProvider => 'ผู้ให้บริการ reverse geocoding';

  @override
  String get amapProviderName => 'Amap';

  @override
  String get amapApiKey => 'Amap API Key';

  @override
  String get amapGcj02Note =>
      'Amap ใช้พิกัด GCJ-02 จะแปลง GPS ของอุปกรณ์ก่อน reverse geocoding';

  @override
  String get contextGranularity => 'ความละเอียดของบริบท';

  @override
  String get granularityCity => 'เมือง';

  @override
  String get granularityDistrict => 'เขต';

  @override
  String get granularityNeighborhood => 'ย่าน';

  @override
  String get granularityStreet => 'ถนน';

  @override
  String get granularityFullAddress => 'ที่อยู่เต็ม (ตัวเลือก)';

  @override
  String get locationFreshness => 'ความสดของตำแหน่ง';

  @override
  String minutesShort(int minutes) {
    return '$minutes นาที';
  }

  @override
  String get oneHour => '1 ชั่วโมง';

  @override
  String get testCurrentLocation => 'ทดสอบตำแหน่งปัจจุบัน';

  @override
  String locationTestFailed(String error) {
    return 'ล้มเหลว: $error';
  }

  @override
  String get locationDebugGps => 'GPS';

  @override
  String get locationDebugReverseGeocode => 'Reverse geocode';

  @override
  String get locationDebugProvider => 'ผู้ให้บริการ';

  @override
  String get locationDebugAgentContext => 'บริบท agent';

  @override
  String get locationDebugSource => 'แหล่งที่มา';

  @override
  String get locationDebugAddressSummary => 'สรุปที่อยู่';

  @override
  String get locationDebugFullAddress => 'ที่อยู่เต็ม';

  @override
  String get locationDebugCoordinates => 'พิกัด';

  @override
  String get locationDebugAccuracy => 'ความแม่นยำ';

  @override
  String get locationDebugReason => 'เหตุผล';

  @override
  String get locationDebugOk => 'OK';

  @override
  String get locationDebugUnavailable => 'ไม่พร้อมใช้งาน';

  @override
  String get locationDebugInjected => 'แนบแล้ว';

  @override
  String get locationDebugNotInjected => 'ยังไม่แนบ';

  @override
  String get locationStatusUpdatedAt => 'อัปเดต';

  @override
  String get locationStatusSuccessTitle => 'ตำแหน่งปัจจุบันพร้อมใช้งาน';

  @override
  String get locationStatusSuccessBody =>
      'C.O.L.O.R. สามารถแนบสรุปตำแหน่งนี้เมื่อบริบทตำแหน่งเกี่ยวข้อง';

  @override
  String get locationStatusApproximateTitle => 'ตำแหน่งโดยประมาณเท่านั้น';

  @override
  String get locationStatusApproximateBody =>
      'ความแม่นยำอยู่ในระดับเมืองหรือพื้นที่ คุณสามารถใช้งานต่อหรือเปิด Precise Location ในการตั้งค่าระบบเพื่อบริบทที่ละเอียดขึ้น';

  @override
  String get locationStatusServiceDisabledTitle => 'ปิดบริการตำแหน่งระบบ';

  @override
  String get locationStatusServiceDisabledBody =>
      'C.O.L.O.R. ใช้เฉพาะ GPS ของอุปกรณ์และจะไม่อนุมานตำแหน่งจากเครือข่ายหรือ IP บน Android เปิดการตั้งค่าตำแหน่ง บน iOS เปิด Settings > Privacy & Security > Location Services';

  @override
  String get locationStatusPermissionDeniedTitle => 'ต้องการสิทธิ์ตำแหน่ง';

  @override
  String get locationStatusPermissionDeniedBody =>
      'อนุญาตให้ C.O.L.O.R. ใช้ตำแหน่งขณะทดสอบหรือเมื่อต้องการบริบทตำแหน่ง ไม่ขอสิทธิ์ตลอดเวลา';

  @override
  String get locationStatusPermissionForeverTitle => 'สิทธิ์ตำแหน่งถูกบล็อก';

  @override
  String get locationStatusPermissionForeverBody =>
      'เปิดการตั้งค่าแอปและอนุญาตตำแหน่งสำหรับ C.O.L.O.R. บน iOS ใช้ While Using the App ก็เพียงพอ';

  @override
  String get locationStatusDisabledTitle => 'ปิดบริบทตำแหน่ง';

  @override
  String get locationStatusDisabledBody =>
      'เปิดสวิตช์ด้านบนและบันทึกเมื่อต้องการให้ C.O.L.O.R. แนบตำแหน่งอุปกรณ์ในบริบท agent';

  @override
  String get locationStatusGeocodeUnavailableTitle =>
      'GPS ใช้งานได้ แต่ค้นหาที่อยู่ล้มเหลว';

  @override
  String get locationStatusGeocodeUnavailableBody =>
      'C.O.L.O.R. มีพิกัดแต่จะไม่แนบบริบท GPS เท่านั้นใน agent ตรวจสอบผู้ให้บริการ reverse geocoding แล้วลองอีกครั้ง';

  @override
  String get locationStatusUnavailableTitle => 'ตำแหน่งไม่พร้อมใช้งาน';

  @override
  String get locationStatusUnavailableBody =>
      'ตรวจสอบบริการตำแหน่งระบบและสิทธิ์แอป แล้วทดสอบอีกครั้ง';

  @override
  String get allowLocationPermissionButton => 'อนุญาตสิทธิ์ตำแหน่ง';

  @override
  String get openAppSettingsButton => 'เปิดการตั้งค่าแอป';

  @override
  String get openLocationSettingsButton => 'เปิดการตั้งค่าตำแหน่ง';

  @override
  String get locationSettingsOpenFailed => 'ไม่สามารถเปิดการตั้งค่าระบบ';

  @override
  String locationActionFailed(String error) {
    return 'การดำเนินการตำแหน่งล้มเหลว: $error';
  }

  @override
  String get settingsSearchPlaceholder => 'ค้นหาการตั้งค่า...';

  @override
  String get settingsSearchEmpty => 'ไม่พบการตั้งค่าที่ตรงกัน';

  @override
  String get importCharacterCard => 'นำเข้าตัวละคร / สกิล';

  @override
  String get firstMessageLabel => 'ข้อความแรก';

  @override
  String get firstMessageHint =>
      'ข้อความทักทายเมื่อเริ่มการสนทนาครั้งแรก (ไม่บังคับ)';

  @override
  String get systemPromptOverrideLabel => 'แทนที่ System Prompt';

  @override
  String get systemPromptOverrideHint =>
      'แทนที่ system prompt เริ่มต้น (ขั้นสูง ไม่บังคับ)';

  @override
  String get postHistoryInstructionsLabel => 'คำสั่งหลังประวัติ';

  @override
  String get postHistoryInstructionsHint =>
      'คำสั่งที่แทรกหลังประวัติแชท ก่อนตอบ (ไม่บังคับ)';

  @override
  String get mesExampleLabel => 'ตัวอย่างข้อความ';

  @override
  String get mesExampleHint => 'ตัวอย่างบทสนทนาแสดงสไตล์ตัวละคร (ไม่บังคับ)';

  @override
  String get worldBookTitle => 'World Book';

  @override
  String get worldBookSubtitle =>
      'ความรู้พื้นหลังที่แทรกเมื่อคำสำคัญถูกทริกเกอร์';

  @override
  String get characterMemoryTitle => 'ความทรงจำตัวละคร';

  @override
  String get characterMemorySubtitle =>
      'พลวัตความสัมพันธ์และความทรงจำในการโต้ตอบระหว่างตัวละครและผู้ใช้';

  @override
  String get addTooltip => 'เพิ่ม';

  @override
  String get constantBadge => 'ค่าคงที่';

  @override
  String worldEntryFallbackName(Object index) {
    return 'รายการ $index';
  }

  @override
  String keywordsPrefix(Object keys) {
    return 'คำสำคัญ: $keys';
  }

  @override
  String memoryFallbackName(Object index) {
    return 'ความทรงจำ $index';
  }

  @override
  String get addWorldEntry => 'เพิ่มรายการ World Book';

  @override
  String get editWorldEntry => 'แก้ไขรายการ World Book';

  @override
  String get commentTitleLabel => 'ความคิดเห็น / หัวข้อ';

  @override
  String get entryDescriptionHint => 'คำอธิบายรายการ (ไม่บังคับ)';

  @override
  String get triggerKeywordsLabel => 'คำสำคัญทริกเกอร์';

  @override
  String get triggerKeywordsHint =>
      'คั่นด้วยเครื่องหมายจุลภาค เช่น: magic, spell';

  @override
  String get contentLabel => 'เนื้อหา';

  @override
  String get worldEntryContentHint =>
      'ความรู้พื้นหลังที่แทรกเมื่อคำสำคัญทริกเกอร์';

  @override
  String get enabledCheckbox => 'เปิดใช้งาน';

  @override
  String get addMemory => 'เพิ่มความทรงจำ';

  @override
  String get editMemory => 'แก้ไขความทรงจำ';

  @override
  String get memoryLabelField => 'ป้ายกำกับ';

  @override
  String get memoryLabelHint => 'ตัวระบุเฉพาะ เช่น: ความชอบชื่อ';

  @override
  String get memoryContentHint => 'เนื้อหาความทรงจำ';

  @override
  String get salienceLabel => 'ความสำคัญ: ';

  @override
  String get labelCannotBeEmpty => 'ป้ายกำกับต้องไม่ว่าง';

  @override
  String importSuccess(Object name) {
    return 'นำเข้า $name สำเร็จ';
  }

  @override
  String importFailed(Object error) {
    return 'นำเข้าล้มเหลว: $error';
  }

  @override
  String get skillDescriptionLabel => 'สรุปทักษะ';

  @override
  String skillReferencesCount(Object count) {
    return 'ไฟล์อ้างอิง $count ไฟล์ (บันทึกในพื้นที่ทำงานของตัวละครหลังนำเข้าและอ่านเมื่อจำเป็น)';
  }

  @override
  String get supportedFormats => 'รูปแบบที่รองรับ';

  @override
  String get tavernImportDescription =>
      '• บัตรตัวละคร SillyTavern V2 (.json)\n• รูป PNG ที่ฝังบัตร (.png)\n\nฟิลด์เช่น persona, World Book ฯลฯ จะถูกแมปไปยังรูปแบบตัวละคร C.O.L.O.R. อัตโนมัติ\n• สกิลบุคลิกภาพ (.md / .zip ที่มี SKILL.md)\n\nฟิลด์อย่าง persona และ world book จะถูกแมปเป็นรูปแบบ C.O.L.O.R. โดยอัตโนมัติ ไฟล์สกิลจะกลายเป็นตัวละครและไฟล์อ้างอิงจะถูกเก็บในพื้นที่ทำงานของตัวละครนั้น';

  @override
  String get pickCharacterFile => 'เลือกไฟล์ตัวละคร';

  @override
  String get repickFile => 'เลือกไฟล์อื่น';

  @override
  String get personaSettingSection => 'บุคลิก';

  @override
  String get systemPromptSection => 'System Prompt';

  @override
  String worldEntriesCount(Object count) {
    return 'World Book: $count รายการ';
  }

  @override
  String fileLabel(Object filename) {
    return 'ไฟล์: $filename';
  }

  @override
  String conflictWarning(Object names) {
    return 'มีตัวละครชื่อเดียวกันอยู่แล้ว: $names การนำเข้าจะสร้างตัวละครใหม่โดยไม่เขียนทับตัวที่มีอยู่';
  }

  @override
  String get setPrimaryCompanionTitle => 'ตั้งเป็นคู่หูหลัก';

  @override
  String get setPrimaryCompanionSubtitle =>
      'ตั้งเป็นคู่หูหลักอัตโนมัติหลังนำเข้า';

  @override
  String get confirmImport => 'ยืนยันการนำเข้า';

  @override
  String get chatBackground => 'พื้นหลังแชท';

  @override
  String get chooseChatBackgroundImage => 'เลือกรูปพื้นหลัง';

  @override
  String get earlyUpdateSettingsTitle => 'อัปเดต Early access';

  @override
  String get earlyUpdateSettingsDesc =>
      'ตรวจสอบ GitHub pre-releases สำหรับ Early APK ที่ตรงกัน ดาวน์โหลด และส่งให้ตัวติดตั้ง Android';

  @override
  String get earlyUpdateUnsupported =>
      'อัปเดต Early ใช้ได้เฉพาะใน Android Early build';

  @override
  String get earlyUpdateAutoCheckTitle => 'ตรวจสอบอัปเดตอัตโนมัติ';

  @override
  String get earlyUpdateAutoCheckDesc =>
      'ตรวจสอบเมื่อเริ่มต้นได้มากที่สุดทุก 12 ชั่วโมง';

  @override
  String get earlyUpdateWifiOnlyTitle => 'ดาวน์โหลดเฉพาะ Wi-Fi';

  @override
  String get earlyUpdateWifiOnlyDesc =>
      'ข้ามการดาวน์โหลดอัปเดตเมื่อใช้ข้อมูลมือถือ';

  @override
  String get earlyUpdateAutoInstallTitle => 'ดาวน์โหลดและติดตั้งอัตโนมัติ';

  @override
  String get earlyUpdateAutoInstallDesc =>
      'เมื่อพบ build ใหม่ จะดาวน์โหลดและเปิดตัวติดตั้ง Android อัตโนมัติ';

  @override
  String get earlyUpdateCheckNow => 'ตรวจสอบตอนนี้';

  @override
  String get earlyUpdateChecking => 'กำลังตรวจสอบ GitHub pre-releases...';

  @override
  String get earlyUpdateSkippedMobile => 'ข้ามเพราะเปิดดาวน์โหลดเฉพาะ Wi-Fi';

  @override
  String get earlyUpdateNoUpdate => 'คุณใช้ Early build ล่าสุดอยู่แล้ว';

  @override
  String earlyUpdateFound(Object version, Object build) {
    return 'มี Early build $version+$build';
  }

  @override
  String get earlyUpdateDownloadAndInstall => 'ดาวน์โหลดและติดตั้ง';

  @override
  String get earlyUpdateDownloadInProgress => 'กำลังดาวน์โหลดอัปเดต...';

  @override
  String earlyUpdateDownloadingPercent(Object percent) {
    return 'กำลังดาวน์โหลดอัปเดต: $percent%';
  }

  @override
  String get earlyUpdateDownloadReadyToInstall =>
      'ดาวน์โหลดแพ็กเกจอัปเดตแล้ว พร้อมติดตั้ง';

  @override
  String get earlyUpdateInstallDownloadedPackage =>
      'ติดตั้งแพ็กเกจที่ดาวน์โหลด';

  @override
  String get earlyUpdateClearDownloadedPackage => 'ล้างแพ็กเกจที่ดาวน์โหลด';

  @override
  String get earlyUpdateClearDownloadedPackageSuccess =>
      'ล้างแพ็กเกจอัปเดตที่ดาวน์โหลดแล้ว';

  @override
  String get earlyUpdateInstallStarted => 'เปิดตัวติดตั้ง Android แล้ว';

  @override
  String get earlyUpdateInstallPermissionRequired =>
      'อนุญาตให้ C.O.L.O.R. ติดตั้งแอปที่ไม่รู้จัก แล้วแตะดาวน์โหลดและติดตั้งอีกครั้ง';

  @override
  String earlyUpdateLastChecked(Object time) {
    return 'ตรวจสอบล่าสุด: $time';
  }

  @override
  String earlyUpdateCheckFailed(Object error) {
    return 'ตรวจสอบอัปเดตล้มเหลว: $error';
  }

  @override
  String get earlyUpdateDialogTitle => 'มีอัปเดต Early';

  @override
  String get earlyUpdateReleaseNotes => 'บันทึกการเผยแพร่';

  @override
  String get dismissAllNotifications => 'ล้างทั้งหมด';

  @override
  String get dismissByType => 'ล้างตามประเภท';

  @override
  String get dismissTypeSystemAction => 'การเตือนและกิจกรรม';

  @override
  String get dismissTypeClarification => 'การชี้แจง';

  @override
  String get dismissTypeCardUpdate => 'อัปเดตบัตร';

  @override
  String dismissedCount(Object count) {
    return 'ล้างแล้ว $count รายการ';
  }

  @override
  String get dataImportTitle => 'นำเข้าไฟล์';

  @override
  String get dataImportSettingsDescription =>
      'นำไฟล์เก่าเข้า C.O.L.O.R. แล้วตัดสินใจว่าจะจัดระเบียบหรือไม่';

  @override
  String get dataImportDescription =>
      'เลือกบันทึกเก่า บันทึกที่ส่งออก เอกสาร หรือไฟล์ ZIP C.O.L.O.R. จะบันทึกสำเนาก่อนและไม่แตะต้องไฟล์ต้นฉบับ หลังนำเข้า คุณสามารถตัดสินใจว่า C.O.L.O.R. ควรช่วยจัดระเบียบหรือไม่';

  @override
  String get dataImportSelectFiles => 'เลือกไฟล์ที่จะนำเข้า';

  @override
  String get dataImportImporting => 'กำลังบันทึกไฟล์...';

  @override
  String get dataImportSuccess => 'บันทึกไฟล์ใน C.O.L.O.R. แล้ว';

  @override
  String get dataImportOnlyStored => 'บันทึกไฟล์แล้ว ยังไม่เริ่มการจัดระเบียบ';

  @override
  String get dataImportQueued =>
      'C.O.L.O.R. จะจัดระเบียบการนำเข้านี้ในพื้นหลัง';

  @override
  String get dataImportResultTitle => 'นำเข้าเสร็จสิ้น';

  @override
  String dataImportResultSummary(Object count) {
    return 'บันทึก $count ไฟล์แล้ว คุณสามารถจัดระเบียบตอนนี้หรือเก็บเป็นวัสดุต้นฉบับ';
  }

  @override
  String dataImportRenamedConflicts(Object count) {
    return '$count รายการมีชื่อซ้ำและถูกเปลี่ยนชื่อเพื่อไม่ให้เขียนทับ';
  }

  @override
  String dataImportSkippedUnsafeEntries(Object count) {
    return 'ข้ามรายการในไฟล์บีบอัดที่ผิดปกติ $count รายการ ส่วนที่เหลือนำเข้าตามปกติ';
  }

  @override
  String get dataImportChooseProcessing => 'จัดระเบียบไฟล์เหล่านี้';

  @override
  String get dataImportProcessTitle => 'จัดระเบียบการนำเข้านี้?';

  @override
  String dataImportProcessPrompt(Object count) {
    return 'คุณนำเข้า $count ไฟล์ เลือกว่า C.O.L.O.R. ควรจัดระเบียบตอนนี้หรือเก็บต้นฉบับไว้';
  }

  @override
  String get dataImportProcessKnowledgeBase => 'จัดระเบียบลงฐานความรู้';

  @override
  String get dataImportProcessKnowledgeBaseDesc =>
      'เหมาะสำหรับเอกสาร บันทึก วัสดุโครงการ และอ้างอิง C.O.L.O.R. จะดึงข้อมูลที่มีประโยชน์และจัดกลุ่มเพื่อใช้ในภายหลัง';

  @override
  String get dataImportProcessTimelineCards => 'สร้างบันทึกไทม์ไลน์';

  @override
  String get dataImportProcessTimelineCardsDesc =>
      'เหมาะสำหรับไดอารี่ บันทึกแชท ประวัติกิจกรรม และการส่งออกเก่า C.O.L.O.R. จะแปลงเนื้อหาตามเวลาเป็นบันทึกเมื่อเหมาะสม';

  @override
  String get dataImportImpactNone =>
      'C.O.L.O.R. จะเก็บไฟล์ต้นฉบับเท่านั้น จะไม่เริ่มการจัดระเบียบ AI';

  @override
  String get dataImportImpactKnowledgeBase =>
      'C.O.L.O.R. จะอ่านไฟล์เหล่านี้และจัดระเบียบข้อมูลระยะยาวที่มีประโยชน์ลงในฐานความรู้ จะไม่สร้างบันทึกไทม์ไลน์โดยอัตโนมัติ';

  @override
  String get dataImportImpactTimelineCards =>
      'C.O.L.O.R. จะอ่านไฟล์เหล่านี้และสร้างบันทึกไทม์ไลน์สำหรับเหตุการณ์ในชีวิตหรือประวัติที่มีวันที่เมื่อเหมาะสม จะไม่จัดระเบียบฐานความรู้โดยอัตโนมัติ';

  @override
  String get dataImportImpactBoth =>
      'C.O.L.O.R. จะพยายามสร้างบันทึกไทม์ไลน์และจัดระเบียบข้อมูลที่นำกลับมาใช้ได้ลงในฐานความรู้ เหมาะสำหรับคลังส่วนตัวที่สมบูรณ์';

  @override
  String get dataImportFinish => 'เก็บไว้อย่างเดียว';

  @override
  String get noImages => 'ไม่มีรูปภาพ';

  @override
  String get noMessages => 'ไม่มีข้อความ';

  @override
  String get sketchContent => 'เนื้อหาสเก็ตช์';

  @override
  String get emptyFolder => 'โฟลเดอร์ว่าง';

  @override
  String get usernameAlreadyTaken => 'ชื่อผู้ใช้นี้ถูกใช้แล้ว';

  @override
  String get registrationFailed => 'ลงทะเบียนล้มเหลว';

  @override
  String get loginFailed => 'เข้าสู่ระบบล้มเหลว';

  @override
  String get paymentCreationFailed => 'ไม่สามารถเริ่มการชำระเงิน';

  @override
  String get completePayment => 'ชำระเงินให้เสร็จ';

  @override
  String get commentReplyToYou => 'คุณ';

  @override
  String get commentAuthorUser => 'ผู้ใช้';

  @override
  String get commentAuthorAi => 'AI';

  @override
  String get authorizationCancelled => 'ยกเลิกการอนุญาตแล้ว';

  @override
  String timelineWeekNumberLabel(Object week) {
    return 'สัปดาห์ $week';
  }

  @override
  String get timelineWeekLabel => 'สัปดาห์';

  @override
  String get eventCardDefaultTitle => 'กิจกรรม';

  @override
  String get memoryNoLongTermYet => 'ยังไม่มีความทรงจำระยะยาว';

  @override
  String get memoryNoRecentBuffer => 'ไม่มีความทรงจำล่าสุดในบัฟเฟอร์';

  @override
  String get memoryGeneralSubject => 'ทั่วไป';

  @override
  String get debugging => 'การดีบัก';

  @override
  String get agentStates => 'สถานะเอเจนต์';

  @override
  String get logLevel => 'ระดับ: ';

  @override
  String taskIdLabel(Object id) {
    return 'ID: $id';
  }

  @override
  String taskBizIdLabel(Object bizId) {
    return 'BizID: $bizId';
  }

  @override
  String taskStatusLabel(Object status) {
    return 'สถานะ: $status';
  }

  @override
  String taskScheduledLabel(Object date) {
    return 'กำหนดเวลา: $date';
  }

  @override
  String taskCompletedLabel(Object date) {
    return 'เสร็จสิ้น: $date';
  }

  @override
  String get oauthCouldNotLaunchBrowser =>
      'ไม่สามารถเปิดเบราว์เซอร์สำหรับ OAuth';

  @override
  String get authorizationTimedOut => 'การอนุญาตหมดเวลา';

  @override
  String get libraryImportant => 'เอกสารสำคัญ';

  @override
  String get libraryTopics => 'เรียกดูตามหัวข้อ';

  @override
  String get libraryOriginals => 'เอกสารต้นฉบับ';

  @override
  String get libraryImport => 'นำเข้า';

  @override
  String get libraryPin => 'ปักหมุดที่หน้าแรก';

  @override
  String get libraryUnpin => 'เลิกปักหมุด';

  @override
  String get libraryHide => 'ซ่อนจากหน้าแรก';

  @override
  String get libraryShow => 'แสดงที่หน้าแรก';

  @override
  String get libraryOpen => 'เปิดเอกสาร';

  @override
  String get libraryOrganize => 'จัดระเบียบเอกสาร';

  @override
  String get libraryOrganizeDraft =>
      'ช่วยจัดระเบียบไฟล์นี้ ถามก่อนว่าต้องการแก้อะไรและแสดงข้อเสนอเพื่อยืนยันก่อนบันทึก';

  @override
  String libraryDocCount(int count) {
    return 'ไฟล์ Markdown $count ไฟล์';
  }

  @override
  String libraryTaskProgress(int done, int total) {
    return 'เสร็จแล้ว $done จาก $total';
  }

  @override
  String libraryTopicCount(int count) {
    return 'เอกสาร $count ฉบับ';
  }

  @override
  String get libraryMove => 'ย้ายหรือเปลี่ยนชื่อ';

  @override
  String get hourlyCheckInNotificationTitle => 'What did you do this hour?';

  @override
  String get hourlyCheckInNotificationBody =>
      'Tap and jot it down — a few words is enough.';

  @override
  String get dailyReviewNotificationTitle => 'Time to review today';

  @override
  String get dailyReviewNotificationBody => 'See where your hours went today.';

  @override
  String get recordModeTitle => 'How should this record be saved?';

  @override
  String get recordModeDescription =>
      'Save it directly as a plain card, or let AI organize it. Both still run automatic classification.';

  @override
  String get recordModeDirectCard => 'Direct card';

  @override
  String get recordModeAiOrganize => 'AI organize';

  @override
  String get directRecordSaved => 'Saved as a card.';

  @override
  String get libraryManageCategories => 'Manage categories';

  @override
  String get libraryAddCategory => 'Add category';

  @override
  String get libraryDeleteCategory => 'Delete category';

  @override
  String get libraryCategoryName => 'Category name';

  @override
  String libraryDeleteCategoryConfirm(String name) {
    return 'Delete category \"$name\"?';
  }

  @override
  String get pkmCategoryBuiltIn => 'Built-in';

  @override
  String get libraryDeleteOrganizedCard => 'Delete organized card';

  @override
  String get libraryDeleteOrganizedCardConfirm =>
      'Delete this organized card? Your original records are kept.';

  @override
  String get saveToDevice => 'Save to device';

  @override
  String get shareAttachment => 'Share attachment';

  @override
  String get scheduledSummaryTitle => 'Scheduled summaries';

  @override
  String get scheduledSummaryIntro =>
      'At the scheduled time AI reads your records from that period and creates an editable summary card.';

  @override
  String get scheduledSummaryCostNote =>
      'Generating a summary calls your configured AI model, uses tokens, and needs a network connection.';

  @override
  String get scheduledSummaryPlatformNote =>
      'Android generates summaries in the background at the scheduled time; iOS catches up when the app is opened.';

  @override
  String get scheduledSummaryModelHint =>
      'AI model is not configured yet. Scheduled summaries will fail until you configure one.';

  @override
  String get scheduledSummaryAddCustom => 'Add custom summary';

  @override
  String get scheduledSummarySave => 'Save settings';

  @override
  String get scheduledSummarySaving => 'Saving…';

  @override
  String get scheduledSummarySaved =>
      'Saved. Scheduled summaries will use the new settings.';

  @override
  String scheduledSummarySaveFailed(String error) {
    return 'Save failed: $error';
  }

  @override
  String get scheduledSummaryTime => 'Time';

  @override
  String get scheduledSummaryWeekday => 'Weekday';

  @override
  String get scheduledSummaryMonthDay => 'Day of month';

  @override
  String get scheduledSummaryLastDay => 'Last day of month';

  @override
  String get scheduledSummaryInterval => 'Interval';

  @override
  String get scheduledSummaryUnit => 'Period';

  @override
  String get scheduledSummaryCustomTitle => 'Custom summary';

  @override
  String get scheduledSummaryNameLabel => 'Name';

  @override
  String get scheduledSummaryNameHint => 'e.g. Quarterly review';

  @override
  String get scheduledSummaryDelete => 'Delete';

  @override
  String get scheduledSummaryDeleteConfirm => 'Delete this custom summary?';

  @override
  String get scheduledSummaryCancel => 'Cancel';

  @override
  String get scheduledSummaryConfirm => 'OK';

  @override
  String get scheduledSummaryDay => 'day(s)';

  @override
  String get scheduledSummaryWeek => 'week(s)';

  @override
  String get scheduledSummaryMonth => 'month(s)';

  @override
  String scheduledSummaryEvery(int count, String unit) {
    return 'Every $count $unit';
  }

  @override
  String get scheduledSummaryDaily => 'Daily summary';

  @override
  String get scheduledSummaryWeekly => 'Weekly summary';

  @override
  String get scheduledSummaryMonthly => 'Monthly summary';

  @override
  String scheduledSummaryTagNote(String tag) {
    return 'Generated cards use the #$tag tag.';
  }

  @override
  String scheduledSummaryAtDaily(String time) {
    return 'Every day at $time';
  }

  @override
  String scheduledSummaryAtWeekly(String weekday, String time) {
    return 'Every $weekday at $time';
  }

  @override
  String scheduledSummaryAtMonthly(String day, String time) {
    return 'Every month on $day at $time';
  }

  @override
  String scheduledSummaryAtInterval(int count, String unit, String time) {
    return 'Every $count $unit at $time';
  }

  @override
  String get bottomNavSummary => 'Summary';

  @override
  String get bottomNavAi => 'AI';

  @override
  String get quickNoteDraftRestored => 'กู้คืนฉบับร่างที่ยังไม่ได้บันทึกแล้ว';

  @override
  String get recordImageTitle => 'บันทึกภาพ';

  @override
  String get recordDefaultTitle => 'บันทึก';

  @override
  String get quickNoteTitle => 'Quick note';

  @override
  String get quickNoteHint => 'Jot down whatever comes to mind…';

  @override
  String get quickNotePolish => 'AI polish';

  @override
  String get quickNotePolishing => 'Polishing…';

  @override
  String get quickNotePolishNoText => 'Write something before polishing';

  @override
  String quickNotePolishFailed(Object error) {
    return 'Polish failed: $error';
  }

  @override
  String get quickNoteEmpty => 'Write something, or add a photo or video';

  @override
  String get quickNoteAddAttachment => 'Add';

  @override
  String get quickNoteChooseSource => 'Choose source';

  @override
  String get quickNoteCamera => 'Camera';

  @override
  String get quickNoteGallery => 'Gallery';

  @override
  String get quickNoteFile => 'File';

  @override
  String get summaryTabEmpty =>
      'Your daily, weekly and monthly summaries will appear here';

  @override
  String get summaryTabSettings => 'Scheduled summary settings';

  @override
  String get undo => 'Undo';

  @override
  String quickNoteMediaLimit(int count) {
    return 'At most $count photos or videos per note';
  }

  @override
  String get quickNoteVideoTooLarge => 'Video is too large (max 100 MB)';

  @override
  String get quickNoteAddImage => 'Add image';

  @override
  String get quickNoteAddVideo => 'Add video';

  @override
  String get summarySearchHint => 'Search summaries…';

  @override
  String get summaryFilterAll => 'All';

  @override
  String get summaryEmptySearch => 'No matching summaries';

  @override
  String get summaryDetailTitle => 'Summary details';

  @override
  String get summaryEdit => 'Edit summary';

  @override
  String get summaryEditHint => 'Edit summary content…';

  @override
  String get summaryEmptyContent => 'Summary content cannot be empty';

  @override
  String get summarySaved => 'Saved';

  @override
  String get summaryRegenerate => 'Regenerate';

  @override
  String get summaryRegenerateConfirm =>
      'Regenerate from this period\'s records? Manual edits will be replaced.';

  @override
  String get summaryRegenerated => 'Regenerated';

  @override
  String get summaryGenerating => 'Generating…';

  @override
  String summaryGenerateFailed(String error) {
    return 'Generation failed: $error';
  }

  @override
  String get summaryDeleteConfirm =>
      'Delete this summary? This cannot be undone.';

  @override
  String get summaryRuleDeleted =>
      'The summary rule was deleted, so it cannot be regenerated.';

  @override
  String get summaryNoRecords => 'No records in this period to summarize';

  @override
  String get scheduledSummaryStorageNote =>
      'Summaries are stored on the Summary tab and are no longer added as card tags.';

  @override
  String get scheduledSummaryDuplicateName =>
      'A summary rule with this name already exists';

  @override
  String get summarySaveFailed => 'Save failed. Please try again.';

  @override
  String get cardEditTitle => 'Edit card';

  @override
  String get cardEditTitleHint => 'Title';

  @override
  String get cardEditContentHint => 'Write content… (Markdown supported)';

  @override
  String get cardEditAddTag => 'Add tag';

  @override
  String get cardEditTagHint => 'Tag name';

  @override
  String get cardEditAddMedia => 'Add image or video';

  @override
  String get cardEditReplaceMedia => 'Replace';

  @override
  String get cardEditSaved => 'Saved automatically';

  @override
  String get cardEditSaving => 'Saving…';

  @override
  String get cardEditSaveFailed => 'Save failed, please try again';

  @override
  String get cardEditTitleEmpty => 'Title cannot be empty';

  @override
  String get cardEditRedo => 'Redo';

  @override
  String get cardEditDone => 'Done';

  @override
  String get cardEditHeading => 'Heading';

  @override
  String get cardEditBold => 'Bold';

  @override
  String get cardEditItalic => 'Italic';

  @override
  String get cardEditStrike => 'Strikethrough';

  @override
  String get cardEditBulletList => 'Bullet list';

  @override
  String get cardEditNumberedList => 'Numbered list';

  @override
  String get cardEditChecklist => 'Checklist';

  @override
  String get cardEditQuote => 'Quote';

  @override
  String get cardEditIndent => 'Indent';

  @override
  String get cardEditOutdent => 'Outdent';

  @override
  String get cardEditUndo => 'Undo';

  @override
  String get allowSelfSignedCert => 'Allow self-signed certificate';

  @override
  String get allowSelfSignedCertHint =>
      'Skip HTTPS certificate validation. Only enable for local or self-hosted services you trust.';

  @override
  String get aiPromptsTitle => 'AI Prompts';

  @override
  String get aiPromptsDescription => 'View and edit all built-in AI prompts';

  @override
  String get promptEditorHint =>
      'Changes take effect on the next call. Keep any placeholder syntax shown by the app. Be careful with prompts that control tool calls or output format.';

  @override
  String get promptDynamicNotice =>
      'This prompt receives runtime context. The content shown is the most recently captured default.';

  @override
  String get promptResetDone => 'Prompt reset to default';

  @override
  String get promptSaved => 'Prompt saved';

  @override
  String get promptCustomized => 'Customized';

  @override
  String get promptSearchHint => 'Search prompts...';

  @override
  String get promptNoResults => 'No matching prompts';

  @override
  String get skinSectionTitle => 'สกิน';

  @override
  String get skinDefaultName => 'ค่าเริ่มต้น';

  @override
  String get skinEyeCareName => 'ถนอมสายตา';

  @override
  String get skinNightName => 'กลางคืน';

  @override
  String get tagManagementTitle => 'จัดการแท็ก';

  @override
  String get tagManagementNameRequired => 'ป้อนชื่อแท็ก';

  @override
  String get tagManagementDuplicate => 'มีแท็กนี้อยู่แล้ว';

  @override
  String tagManagementAddFailed(Object error) {
    return 'เพิ่มแท็กไม่สำเร็จ: $error';
  }

  @override
  String tagManagementDeleteTitle(Object tag) {
    return 'ลบแท็ก $tag';
  }

  @override
  String get tagManagementDeleteMessage =>
      'จะลบเฉพาะคำนิยามแท็กเท่านั้น การ์ดที่มีอยู่จะยังคงแท็กนี้ไว้';

  @override
  String tagManagementDeleteFailed(Object error) {
    return 'ลบแท็กไม่สำเร็จ: $error';
  }

  @override
  String get tagManagementHint => 'ป้อนแท็กใหม่ เช่น สรุปรายวัน';

  @override
  String get tagManagementAdd => 'เพิ่ม';

  @override
  String get tagManagementEmpty => 'ยังไม่มีแท็ก พิมพ์ด้านบนเพื่อเพิ่ม';

  @override
  String get settingsWriteFailed => 'บันทึกการตั้งค่าลงอุปกรณ์ไม่ได้';

  @override
  String hourlyCheckInSaveFailed(Object error) {
    return 'บันทึกไม่สำเร็จ: $error';
  }

  @override
  String hourlyCheckInApplyFailed(Object error) {
    return 'บันทึกการตั้งค่าแล้ว แต่ตั้งการแจ้งเตือนไม่สำเร็จ: $error';
  }

  @override
  String get hourlyCheckInUnsupported =>
      'บันทึกแล้ว แต่แพลตฟอร์มนี้ไม่รองรับการแจ้งเตือนตามกำหนด';

  @override
  String get hourlyCheckInPermissionWarning =>
      'บันทึกแล้ว แต่การแจ้งเตือนถูกปิดอยู่ การแจ้งเตือนอาจไม่แสดง — อนุญาตการแจ้งเตือนในการตั้งค่าระบบ';

  @override
  String get hourlyCheckInExactAlarmWarning =>
      'บันทึกแล้ว แต่ปลุกแม่นยำถูกปิดอยู่ การแจ้งเตือนอาจมาล่าช้า';

  @override
  String get hourlyCheckInSaved =>
      'บันทึกแล้ว การแจ้งเตือนจะเป็นไปตามกำหนดใหม่';

  @override
  String get hourlyCheckInEnableTitle => 'เปิดใช้การแจ้งเตือนตามกำหนด';

  @override
  String get hourlyCheckInEnableSubtitle => 'เตือนให้จดสิ่งที่เพิ่งทำ';

  @override
  String get hourlyCheckInIntervalTitle => 'ความถี่ในการแจ้งเตือน';

  @override
  String get hourlyCheckInEveryHour => 'ทุกชั่วโมง';

  @override
  String hourlyCheckInEveryNHours(int hours) {
    return 'ทุก $hours ชั่วโมง';
  }

  @override
  String get hourlyCheckInWindowTitle => 'ช่วงเวลาที่แจ้งเตือน';

  @override
  String get hourlyCheckInFrom => 'จาก';

  @override
  String get hourlyCheckInTo => 'ถึง';

  @override
  String hourlyCheckInActiveTimes(Object times) {
    return 'เวลาแจ้งเตือน: $times';
  }

  @override
  String get hourlyCheckInTimeSeparator => ', ';

  @override
  String get hourlyCheckInReviewTitle => 'การแจ้งเตือนทบทวนตอนเย็น';

  @override
  String get hourlyCheckInReviewSubtitle => 'เตือนทุกวันเวลาเดิมให้ย้อนมอง';

  @override
  String get hourlyCheckInReviewTime => 'เวลาทบทวน';

  @override
  String get hourlyCheckInSaving => 'กำลังบันทึก…';

  @override
  String get hourlyCheckInSave => 'บันทึกการตั้งค่า';

  @override
  String get cardStillProcessing =>
      'การ์ดนี้ยังอยู่ระหว่างการประมวลผล โปรดแก้ไขหลังจากเสร็จสิ้น';

  @override
  String get richNoteUnderline => 'ขีดเส้นใต้';

  @override
  String get richNoteInlineCode => 'โค้ดในบรรทัด';

  @override
  String get richNoteTextColor => 'สีข้อความ';

  @override
  String get richNoteHighlight => 'ไฮไลต์';

  @override
  String get richNoteLink => 'ลิงก์';

  @override
  String get richNoteClearFormatting => 'ล้างการจัดรูปแบบ';

  @override
  String get richNoteCodeBlock => 'บล็อกโค้ด';

  @override
  String get richNoteParagraphNormal => 'ปกติ';

  @override
  String get richNoteAlign => 'จัดแนว';

  @override
  String get richNoteAlignLeft => 'ซ้าย';

  @override
  String get richNoteAlignCenter => 'กลาง';

  @override
  String get richNoteAlignRight => 'ขวา';

  @override
  String get richNoteLinkTextLabel => 'ข้อความ';

  @override
  String personaEmojiMessage(Object emoji) {
    return 'ข้อความอีโมจิ: $emoji';
  }

  @override
  String get personaSendMessage => 'ส่งข้อความ';

  @override
  String get agentStateEmptyHint =>
      'ยังไม่มีไฟล์สถานะเอเจนต์ เรียกใช้เอเจนต์หนึ่งครั้งแล้วรีเฟรช';

  @override
  String get agentStateScrollToTop => 'บน';

  @override
  String get agentStateScrollToBottom => 'ล่าง';

  @override
  String get agentStateFilterHint => 'กรองภายในสถานะนี้...';

  @override
  String get logViewerSearchHint => 'ค้นหาบันทึก...';

  @override
  String get modelConfigRegionLabel => 'ภูมิภาค';

  @override
  String get modelConfigAccessKeyIdLabel => 'ID คีย์การเข้าถึง';

  @override
  String get modelConfigSecretAccessKeyLabel => 'คีย์การเข้าถึงลับ';

  @override
  String get asyncTaskFailedHint => 'ประมวลผลล้มเหลว (แตะเพื่อดูรายละเอียด)';

  @override
  String get asyncTaskPayloadLabel => 'เพย์โหลด:';

  @override
  String get asyncTaskLastErrorLabel => 'ข้อผิดพลาดล่าสุด:';

  @override
  String get asyncTaskResultLabel => 'ผลลัพธ์:';

  @override
  String asyncTaskDetailsTitle(Object type) {
    return 'รายละเอียด $type';
  }

  @override
  String get relatedTimelines => 'ไทม์ไลน์ที่เกี่ยวข้อง';

  @override
  String get cardTotalLabel => 'รวม';

  @override
  String get cardCurrentStreakLabel => 'สถิติต่อเนื่องปัจจุบัน';

  @override
  String get cardDaysLabel => 'วัน';

  @override
  String get cardSnapshotLabel => 'สแนปช็อต';

  @override
  String get videoDefaultTitle => 'วิดีโอ';

  @override
  String get richNoteHideKeyboard => 'ซ่อนแป้นพิมพ์';

  @override
  String get richNoteMoreFormats => 'การจัดรูปแบบเพิ่มเติม';

  @override
  String get richNoteList => 'รายการ';

  @override
  String get appTimePickerTitle => 'Choose time';

  @override
  String get appTimePickerWheelMode => 'Wheels';

  @override
  String get appTimePickerKeyboardMode => 'Keyboard';

  @override
  String get appTimePickerManualHint => 'HH:mm';

  @override
  String get appTimePickerInvalidTime => 'Enter a time between 00:00 and 23:59';

  @override
  String get dayStartSettingTitle => 'Day starts at';

  @override
  String get dayStartSettingSubtitle =>
      'Earlier times still count as the previous day. Defaults to 1:00 AM.';

  @override
  String get dayStartExplanation =>
      'For example, at 01:00, 00:30 still belongs to the previous day. Timeline, summaries, hourly stats and todos all use this boundary.';

  @override
  String get dayStartUpdated => 'Day start updated';

  @override
  String get bottomNavTodo => 'To-dos';

  @override
  String get quickNoteButtonTooltip => 'Quick note';

  @override
  String get todoSegmentDaily => 'Daily';

  @override
  String get todoSegmentWeekly => 'Weekly';

  @override
  String get todoSegmentGoals => 'Goals';

  @override
  String get todoAddItem => 'New todo';

  @override
  String get todoAddGoal => 'New goal';

  @override
  String get todoEditItem => 'Edit todo';

  @override
  String get todoEditGoal => 'Edit goal';

  @override
  String get todoEmptyDaily => 'No todos for this day. Tap + to add one.';

  @override
  String get todoEmptyWeekly => 'No todos for this week. Tap + to add one.';

  @override
  String get todoEmptyGoals => 'No long-term goals. Tap + to add one.';

  @override
  String get todoTitleLabel => 'Title';

  @override
  String get todoNoteLabel => 'Note (optional)';

  @override
  String get todoKindLabel => 'Type';

  @override
  String get todoKindDaily => 'Daily todo';

  @override
  String get todoKindWeekly => 'Weekly todo';

  @override
  String get todoKindOnce => 'One-off';

  @override
  String get todoOnceWhenLabel => 'Date & time';

  @override
  String get todoReminderSection => 'Reminder';

  @override
  String get todoReminderEnable => 'Enable reminder';

  @override
  String get todoReminderModeDaily => 'Daily';

  @override
  String get todoReminderModeWeekly => 'Weekly';

  @override
  String get todoReminderModeInterval => 'Interval';

  @override
  String get todoReminderTimeLabel => 'Reminder time';

  @override
  String get todoReminderWeekdaysLabel => 'Days';

  @override
  String get todoIntervalEvery => 'Every';

  @override
  String get todoIntervalUnitMinutes => 'minutes';

  @override
  String get todoIntervalUnitHours => 'hours';

  @override
  String get todoActiveWindowLabel => 'Active hours';

  @override
  String get todoActiveWindowHint => 'Only remind within this window';

  @override
  String get todoReminderAtDue => 'Remind at due time';

  @override
  String get todoReminderPermissionOff =>
      'Notifications are disabled. Reminders may not appear.';

  @override
  String get todoDecrease => 'Decrease';

  @override
  String get todoIncrease => 'Increase';

  @override
  String get todoValidationTitleRequired => 'Enter a title';

  @override
  String get todoValidationOnceTime => 'Choose a date and time';

  @override
  String get todoDeleteItemTitle => 'Delete todo?';

  @override
  String get todoDeleteItemMessage =>
      'Its completion history and reminders will be removed too.';

  @override
  String get todoDeleteGoalTitle => 'Delete goal?';

  @override
  String get todoDeleteGoalMessage =>
      'Its follow-up cards will be deleted as well. This cannot be undone.';

  @override
  String get todoDeleteFollowUpTitle => 'Delete this follow-up?';

  @override
  String get todoDeleteFollowUpMessage => 'This cannot be undone.';

  @override
  String get todoOverdueSection => 'Overdue';

  @override
  String get todoCompletedSection => 'Completed';

  @override
  String get todoHistoryReadOnly => 'History is read-only';

  @override
  String get todoThisWeek => 'This week';

  @override
  String get todoNoReminder => 'No reminder';

  @override
  String todoReminderSummaryDaily(Object time) {
    return 'Daily at $time';
  }

  @override
  String todoReminderSummaryWeekly(Object weekdays, Object time) {
    return 'Every $weekdays at $time';
  }

  @override
  String todoReminderSummaryIntervalMinutes(
      Object minutes, Object start, Object end) {
    return 'Every $minutes min · $start–$end';
  }

  @override
  String todoReminderSummaryIntervalHours(
      Object hours, Object start, Object end) {
    return 'Every $hours h · $start–$end';
  }

  @override
  String get todoGoalStatusActive => 'In progress';

  @override
  String get todoGoalStatusAchieved => 'Achieved';

  @override
  String get todoGoalStatusArchived => 'Archived';

  @override
  String get todoGoalTarget => 'Target date';

  @override
  String get todoGoalTargetNone => 'No target date';

  @override
  String get todoGoalMarkAchieved => 'Mark achieved';

  @override
  String get todoGoalReopen => 'Reopen';

  @override
  String get todoGoalArchive => 'Archive';

  @override
  String get todoGoalRestore => 'Restore';

  @override
  String get todoGoalLogProgress => 'Log progress';

  @override
  String get todoGoalDetailTitle => 'Goal details';

  @override
  String get todoGoalFollowUpHint => 'Write down where this goal stands…';

  @override
  String get todoGoalFollowUpSaved => 'Progress saved';

  @override
  String get todoGoalFollowUpEmpty =>
      'No follow-up cards yet. Log the first step.';

  @override
  String todoGoalFollowUpsCount(Object count) {
    return '$count updates';
  }

  @override
  String get todoFollowUpSection => 'Follow-ups';

  @override
  String get todoReminderNotificationBody =>
      'Open C.O.L.O.R. to check off this todo';

  @override
  String get goalReminderNotificationBody =>
      'Take a moment to log progress on your goal';

  @override
  String get todoNotificationComplete => 'Complete';

  @override
  String get todoNotificationSnooze => 'Snooze 10 min';

  @override
  String get todoCalendarPrevMonth => 'Previous month';

  @override
  String get todoCalendarNextMonth => 'Next month';

  @override
  String get todoCalendarBackToToday => 'Back to today';

  @override
  String todoItemDoneToast(Object title) {
    return 'Done: $title';
  }

  @override
  String get todoOpenGoalFailed => 'Could not open that goal';

  @override
  String get todoOpenItemFailed => 'This todo no longer exists';

  @override
  String get todoDescriptionLabel => 'Description';

  @override
  String get todoLongTermLabel => 'Long-term';

  @override
  String get todoLongTermHint =>
      'Long-term repeats each cycle; off appears only once';

  @override
  String get todoDateLabel => 'Date';

  @override
  String get todoStartDateLabel => 'Start date';

  @override
  String get todoFutureNoComplete => 'Future — can\'t complete early';

  @override
  String get todoListAddForDay => 'Add a todo for this day';

  @override
  String get todoListAddForWeek => 'Add a todo for this week';

  @override
  String todoWeeklyEveryLabel(Object weekday) {
    return 'Every $weekday';
  }

  @override
  String get todoCalendarPickTitle => 'Jump to year & month';

  @override
  String get todoCalendarYearView => 'Year view';

  @override
  String get todoCalendarPrevYear => 'Previous year';

  @override
  String get todoCalendarNextYear => 'Next year';

  @override
  String get todoCalendarBackToMonth => 'Back to month view';

  @override
  String hourlyCheckInNextDayTime(Object time) {
    return 'Next day $time';
  }

  @override
  String get sidePanelMenuTooltip => 'เปิดเมนู';

  @override
  String get moodDiary => 'บันทึกอารมณ์';

  @override
  String get sidePanelAddTag => 'เพิ่มแท็ก';

  @override
  String get tagListEmpty => 'ยังไม่มีแท็ก';

  @override
  String get tagRenameTitle => 'เปลี่ยนชื่อแท็ก';

  @override
  String get tagRenameHint => 'ใส่ชื่อแท็กใหม่';

  @override
  String tagRenameFailed(String error) {
    return 'เปลี่ยนชื่อไม่สำเร็จ: $error';
  }

  @override
  String tagDeleteTitle(String tag) {
    return 'ลบแท็ก $tag';
  }

  @override
  String get tagDeleteMessage => 'จะลบแท็กนี้ออกจากทุกการ์ด โดยตัวการ์ดยังอยู่';

  @override
  String get moodAdd => 'เพิ่มอารมณ์';

  @override
  String get moodPickerTitle => 'ตอนนี้รู้สึกยังไง?';

  @override
  String get moodCustomTitle => 'อารมณ์กำหนดเอง';

  @override
  String get moodCustomNameHint => 'ตั้งชื่ออารมณ์นี้';

  @override
  String get moodCustomNameRequired => 'ตั้งชื่ออารมณ์ก่อน';

  @override
  String get moodCustomExisting => 'อารมณ์กำหนดเองของฉัน';

  @override
  String get moodCustomEmpty => 'ยังไม่มีอารมณ์กำหนดเอง';

  @override
  String moodCustomDeleteTitle(String name) {
    return 'ลบอารมณ์กำหนดเอง $name';
  }

  @override
  String get moodCustomDeleteMessage =>
      'อารมณ์ที่บันทึกไว้แล้วจะไม่ได้รับผลกระทบ';

  @override
  String get moodCustomEmojiLabel => 'เลือกอีโมจิ';

  @override
  String get moodCustomCategoryLabel => 'อยู่ในกลุ่มไหน?';

  @override
  String get moodContentHint => 'เขียนอะไรก็ได้ (ไม่บังคับ)';

  @override
  String get moodSubmit => 'บันทึก';

  @override
  String get moodEditTitle => 'แก้ไขอารมณ์';

  @override
  String get moodDayEmptyHint => 'ยังไม่มีบันทึก แตะ «เพิ่มอารมณ์» ด้านล่าง';

  @override
  String moodMonthSummary(int days, String mood) {
    return 'เดือนนี้บันทึก $days วัน · พบบ่อยที่สุด: $mood';
  }

  @override
  String get moodMonthSummaryNoMood => 'เดือนนี้ยังไม่มีบันทึก';

  @override
  String get moodDeleteTitle => 'ลบบันทึกอารมณ์นี้?';

  @override
  String moodDayHeader(int month, int day, String weekday) {
    return '$weekday $day/$month';
  }

  @override
  String get moodCategoryHappy => 'สุขใจ';

  @override
  String get moodCategoryCalm => 'สงบ';

  @override
  String get moodCategorySad => 'เศร้า';

  @override
  String get moodCategoryAngry => 'โกรธ';

  @override
  String get moodCategoryFear => 'กลัว';

  @override
  String get moodCategoryTired => 'เหนื่อย';

  @override
  String get moodDefaultHappy => 'ดีใจ,ตื่นเต้น,พอใจ,ซาบซึ้ง';

  @override
  String get moodDefaultCalm => 'สงบ,ผ่อนคลาย,อุ่นใจ,หวัง';

  @override
  String get moodDefaultSad => 'เศร้า,หดหู่,น้อยใจ,เหงา';

  @override
  String get moodDefaultAngry => 'โกรธ,หงุดหงิด,ไม่พอใจ,อิจฉา';

  @override
  String get moodDefaultFear => 'กลัว,กังวล,ประหม่า,กระสับกระส่าย';

  @override
  String get moodDefaultTired => 'เหนื่อย,ง่วง,เบื่อ,เหม่อ';

  @override
  String get sidePanelAllCards => 'การ์ด';

  @override
  String get sidePanelFriend => 'เพื่อนของคุณ';

  @override
  String get timelineSearchHint => 'ค้นหาการ์ด…';

  @override
  String get timelineEmptyFilter => 'ไม่มีการ์ดที่ตรงกัน';

  @override
  String get calendarNoRecords => 'ไม่มีบันทึกในวันนี้';

  @override
  String get calendarClearDate => 'ล้างตัวกรองวันที่';

  @override
  String get widgetEditorTitle => 'การ์ดหน้าจอหลัก';

  @override
  String get widgetTypeNote => 'บันทึก';

  @override
  String get widgetTypeTodo => 'รายการสิ่งที่ต้องทำ';

  @override
  String get widgetTypeGoal => 'ความคืบหน้าของเป้าหมาย';

  @override
  String get widgetTapToEdit => 'แตะเพื่อแก้ไข';

  @override
  String get widgetEmptyTodo => 'วันนี้ไม่มีสิ่งที่ต้องทำ';

  @override
  String get widgetEmptyGoal => 'ยังไม่ได้เลือกเป้าหมาย';

  @override
  String get widgetProgressLabel => 'ความคืบหน้า';

  @override
  String get widgetNoteHint => 'เขียนอะไรสักอย่าง…';

  @override
  String get widgetNoteSavedHint => 'จะบันทึกเป็นการ์ดในไทม์ไลน์ของคุณ';

  @override
  String get widgetSaveAndNew => 'เขียนอีกอัน';

  @override
  String get widgetClearContent => 'ล้างเนื้อหา';

  @override
  String get widgetClearContentConfirm =>
      'การ์ดที่ผูกไว้จะว่างลง ยืนยันล้างเนื้อหา?';

  @override
  String get widgetGoalSelectTitle => 'เลือกเป้าหมาย';

  @override
  String get widgetNoActiveGoals => 'ไม่มีเป้าหมายที่ใช้งานอยู่';

  @override
  String get widgetTodoReadOnlyHint =>
      'แสดงเฉพาะสิ่งที่ต้องทำวันนี้ แตะรายการเพื่อเปิดในแอป';

  @override
  String get widgetGoalReadOnlyHint =>
      'แสดงความคืบหน้าของเป้าหมายที่เลือก แตะเป้าหมายเพื่อดูรายละเอียด';

  @override
  String get widgetSavedToast => 'บันทึกแล้ว';

  @override
  String get widgetSaveEmptyNote => 'เขียนเนื้อหาก่อน';

  @override
  String widgetGoalProgressText(Object count, Object target) {
    return 'ติดตาม $count รายการ · เป้าหมาย $target';
  }

  @override
  String widgetGoalProgressNoTarget(Object count) {
    return 'ติดตาม $count รายการ';
  }

  @override
  String widgetEditorLoadFailed(Object error) {
    return 'บันทึกไม่สำเร็จ: $error';
  }

  @override
  String get widgetNoteCardMissing =>
      'การ์ดที่ผูกไว้ไม่มีอยู่แล้ว เขียนเนื้อหาเพื่อบันทึกการ์ดใหม่';

  @override
  String get featureNotAvailableYet => 'ยังไม่เปิดให้บริการ';

  @override
  String get checkForUpdates => 'ตรวจสอบการอัปเดต';

  @override
  String get checkForUpdatesDesc => 'ตรวจสอบเวอร์ชันใหม่';

  @override
  String get quickNoteTimeNow => 'ตอนนี้';

  @override
  String get quickNoteAiOrganize => 'จัดระเบียบด้วย AI';

  @override
  String get quickNoteEnrichTemplate => 'เสริมเทมเพลตด้วย AI';

  @override
  String get quickNoteTemplate => 'เทมเพลตการ์ด';

  @override
  String get quickNoteTemplateAiOnlyHint => 'ต้องเปิดใช้การเสริมเทมเพลตด้วย AI';

  @override
  String get goalProgressTitle => 'ความคืบหน้าเป้าหมาย';

  @override
  String goalProgressLabel(int percent) {
    return '$percent%';
  }

  @override
  String get goalProgressAuto => 'อัตโนมัติ';

  @override
  String get goalProgressEdit => 'ปรับความคืบหน้า';

  @override
  String get goalProgressReset => 'กลับเป็นอัตโนมัติ';

  @override
  String get goalMilestonesTitle => 'ไมล์สโตน';

  @override
  String get goalMilestoneAdd => 'เพิ่มไมล์สโตน';

  @override
  String get goalMilestoneEmpty =>
      'ยังไม่มีไมล์สโตน แบ่งเป้าหมายเป็นขั้นเล็ก ๆ';

  @override
  String get goalMilestoneHint => 'ชื่อไมล์สโตน';

  @override
  String get todoArchive => 'เก็บถาวร';

  @override
  String get todoUnarchive => 'เลิกเก็บถาวร';

  @override
  String get todoArchiveView => 'เก็บถาวรแล้ว';

  @override
  String get todoArchiveEmpty => 'ยังไม่มีรายการที่เก็บถาวร';

  @override
  String get todoSearchHint => 'ค้นหางาน…';

  @override
  String get todoFilterAll => 'ทั้งหมด';

  @override
  String get todoFilterPending => 'ยังไม่เสร็จ';

  @override
  String get todoFilterDone => 'เสร็จแล้ว';

  @override
  String get todoSearchEmpty => 'ไม่พบงานที่ตรงกัน';

  @override
  String get moodSearchHint => 'ค้นหาอารมณ์หรือบันทึก…';

  @override
  String get moodSearchEmpty => 'ไม่พบบันทึกที่ตรงกัน';

  @override
  String get moodTrendTitle => 'แนวโน้มอารมณ์';

  @override
  String get moodTrendMonth => '30 วันล่าสุด';

  @override
  String get moodTrendYear => '12 เดือนล่าสุด';

  @override
  String get moodDistributionTitle => 'การกระจายอารมณ์';

  @override
  String moodTrendTotal(int count) {
    return '$count รายการ';
  }

  @override
  String get moodTrendEmpty => 'ไม่มีบันทึกในช่วงนี้';

  @override
  String get summaryManualGenerate => 'สร้างสรุป';

  @override
  String get summaryManualToday => 'สรุปวันนี้';

  @override
  String get summaryManualWeek => 'สรุปสัปดาห์นี้';

  @override
  String get summaryManualCustom => 'ช่วงที่กำหนดเอง';

  @override
  String get summaryManualPickStart => 'เลือกวันเริ่มต้น';

  @override
  String get summaryManualPickEnd => 'เลือกวันสิ้นสุด';

  @override
  String get summaryManualDone => 'สร้างสรุปแล้ว';

  @override
  String get personaChatCopy => 'คัดลอก';

  @override
  String get personaChatQuote => 'อ้างอิง';

  @override
  String get personaChatCopied => 'คัดลอกแล้ว';

  @override
  String get personaChatSearch => 'ค้นหาแชต';

  @override
  String get personaChatSearchHint => 'ค้นหาข้อความ…';

  @override
  String get personaChatSearchEmpty => 'ไม่พบข้อความที่ตรงกัน';

  @override
  String personaChatSearchCount(int count) {
    return 'พบ $count รายการ';
  }

  @override
  String get personaChatMenu => 'เพิ่มเติม';

  @override
  String get personaChatCharacterSettings => 'ตั้งค่าตัวละคร';

  @override
  String get personaChatManageCharacters => 'จัดการตัวละคร';

  @override
  String get personaChatSendImage => 'ส่งรูปภาพ';

  @override
  String get personaChatImageFailed => 'ส่งรูปภาพไม่สำเร็จ';

  @override
  String get skillFilesTitle => 'ไฟล์ทักษะ';

  @override
  String get skillFilesSubtitle =>
      'SKILL.md และเอกสารอ้างอิงที่นำเข้า ลบหรือเพิ่มไฟล์ได้';

  @override
  String get skillFilesEmpty => 'ยังไม่มีไฟล์ทักษะ เพิ่มแพ็กเกจ .md หรือ .zip';

  @override
  String get skillFilesAdd => 'เพิ่มไฟล์';

  @override
  String skillFileDeleteConfirm(String name) {
    return 'ลบ \"$name\" ออกจากพื้นที่ทำงานของตัวละคร?';
  }

  @override
  String skillFilesImportFailed(String error) {
    return 'ทำงานไม่สำเร็จ: $error';
  }

  @override
  String get skillFilesAdded => 'เพิ่มไฟล์แล้ว';

  @override
  String get skillFileDeleted => 'ลบไฟล์แล้ว';

  @override
  String get skinFollowSystemName => 'ตามระบบ';

  @override
  String get welcomeEmptySubtitle =>
      'จดบันทึกแรก หรือตั้งค่า AI ให้ช่วยจัดระเบียบ';

  @override
  String get welcomeUseLocal => 'ใช้แบบออฟไลน์';

  @override
  String get welcomeSetupAi => 'ตั้งค่า AI';

  @override
  String get welcomeFirstRecord => 'เขียนบันทึกแรก';

  @override
  String get exportDataTitle => 'ส่งออกข้อมูล';

  @override
  String get exportDataSubtitle =>
      'ส่งออก Markdown รูปภาพ และ CSV งาน / อารมณ์';

  @override
  String get exportRangeWeek => '7 วันล่าสุด';

  @override
  String get exportRangeMonth => '30 วันล่าสุด';

  @override
  String get exportRangeCustom => 'ช่วงกำหนดเอง';

  @override
  String get exportPickStart => 'เลือกวันเริ่ม';

  @override
  String get exportPickEnd => 'เลือกวันสิ้นสุด';

  @override
  String get exportDone => 'ส่งออกเสร็จสิ้น';

  @override
  String exportFailed(String error) {
    return 'ส่งออกไม่สำเร็จ: $error';
  }

  @override
  String get friendsTabChats => 'Chats';

  @override
  String get friendsTabContacts => 'Contacts';

  @override
  String get friendsSearchHint => 'Search friends or messages';

  @override
  String get friendsPinChat => 'Pin chat';

  @override
  String get friendsUnpinChat => 'Unpin chat';

  @override
  String get friendsMuteChat => 'Mute notifications';

  @override
  String get friendsUnmuteChat => 'Unmute notifications';

  @override
  String get friendsClearChat => 'Clear chat history';

  @override
  String get friendsClearChatConfirmTitle => 'Clear chat history?';

  @override
  String get friendsClearChatConfirmBody =>
      'Remove all messages with this friend? This cannot be undone.';

  @override
  String get friendsChatCleared => 'Chat history cleared';

  @override
  String get friendsNoMessagesYet => 'Tap to start chatting';

  @override
  String get friendsImageMessagePreview => '[Image]';

  @override
  String get friendsDisabledSection => 'Disabled';

  @override
  String get friendsPrimaryBadge => 'Primary';
}
