# فایل: ai_response_curves.gd
# کتابخانه منحنی پاسخ — هسته ریاضی سیستم IAUS (الگوی Dave Mark / Infinite Axis Utility System).
# کاملاً pure و بدون حالت: ورودی نرمال‌شده ۰..۱ → خروجی ۰..۱.
# هیچ دسترسی به صحنه/RNG جهانی ندارد (قرارداد پروژه: قطعیت، مثل aether_rules).
class_name AiResponseCurves
extends RefCounted


# --- منحنی‌های پایه ---

## خطی: y = m·x + b با کلمپ ۰..۱ (محورهای خطی مثل فاصله)
static func linear(x: float, m: float = 1.0, b: float = 0.0) -> float:
	return clampf(m * x + b, 0.0, 1.0)


## درجه‌۲: y = m·x² + k·x + b — برای «هرچه بیشتر، به‌شدت بیشتر» (خوشه دشمن، نیاز فوری)
static func quadratic(x: float, m: float = 1.0, k: float = 0.0, b: float = 0.0) -> float:
	var xv := maxf(0.0, x)
	return clampf(m * xv * xv + k * xv + b, 0.0, 1.0)


## لجستیک: مرز تصمیم نرم دور x0 — برای آستانه‌های ترس/جان (k = شیب)
static func logistic(x: float, k: float = 8.0, x0: float = 0.5) -> float:
	return clampf(1.0 / (1.0 + exp(-k * (x - x0))), 0.0, 1.0)


## معکوس لجستیک: رشد با بازده نزولی — برای حافظه/مهارت تجمعی
static func logit(x: float, k: float = 6.0) -> float:
	var xv := clampf(x, 0.001, 0.999)
	return clampf(1.0 / (1.0 + exp(-k * (xv - 0.5) * 4.0)), 0.0, 1.0)


## وارون خطی: 1 − x — برای «هرچه نزدیک‌تر/سالم‌تر...»
static func inverse(x: float) -> float:
	return clampf(1.0 - maxf(0.0, x), 0.0, 1.0)


# --- ترکیب امتیاز گزینه‌ها ---

## امتیاز گزینه = حاصل‌ضرب محورها (IAUS: هر محور «وتو» نرم است)
static func score(axes: Array[float]) -> float:
	var product := 1.0
	for a in axes:
		product *= clampf(a, 0.0, 1.0)
	return product


## انتخاب برنده با نویز Dave Mark: هر امتیاز + نویز کوچکِ تأمین‌شده از RNG قطعی عامل
## (rng از بیرون داده می‌شود تا قطعیت هر عامل حفظ شود)
static func choose(scores: Array[float], rng: RandomNumberGenerator, randomness: float = 0.05) -> int:
	if scores.is_empty():
		return -1
	var best := -1.0
	var best_index := 0
	for i in scores.size():
		var value := clampf(scores[i], 0.0, 1.0) + rng.randf() * randomness
		if value > best:
			best = value
			best_index = i
	return best_index


## هیسترزیس: گزینه چالش‌گر فقط وقتی جایگزین می‌شود که به‌قدر کافی بهتر باشد
## (جلوگیری از لرزش تصمیم بین دو گزینه نزدیک)
static func better(current: float, challenger: float, margin: float = 0.15) -> bool:
	if current <= 0.0:
		return challenger > 0.0
	return challenger >= current * (1.0 + margin) and challenger >= current + 0.02
