# ملاحظات الخادم
يلزم تنفيذ خادم دائم وقاعدة بيانات قبل الاستخدام العام. لا تستخدم تخزين الذاكرة المؤقتة للحسابات أو المهام في الإنتاج.
نقاط API التي تتوقعها واجهة الهاتف:
- POST /auth/register
- POST /auth/login
- POST /telegram/check
- POST /builds (multipart field: project)
- GET /builds/:id
