//+------------------------------------------------------------------------+
//| TradeAssistant Framework                                                |
//+------------------------------------------------------------------------+
//| File     : TA_MathUtil.mqh                                              |
//| Module   : 00_Foundation/Utility                                        |
//| Task     : 105 - Utilities (Math Utility)                               |
//| Purpose  : Fungsi bantu matematika generik lintas-Layer, terutama       |
//|            perbandingan floating point yang aman (double di MQL5 tidak  |
//|            boleh dibandingkan '==' langsung) dan clamp/normalisasi      |
//|            angka, sehingga Module Domain/Trading (Phase 07-09) tidak    |
//|            menduplikasi epsilon-comparison-nya sendiri secara berbeda.  |
//| Version  : 1.0                                                          |
//| Status   : IMPLEMENTATION                                               |
//|                                                                         |
//| Depends On :                                                           |
//|     Source/00_Foundation/Common/TA_Namespace.mqh   (Task 102)           |
//|     Source/00_Foundation/Types/TA_BaseTypes.mqh     (Task 103)          |
//|                                                                         |
//| Cakupan (D22 - Domain Engine adalah Owner mutlak datanya) :             |
//|     File ini HANYA memuat operasi matematika generik (bukan formula     |
//|     domain SMC seperti perhitungan FVG midpoint/OB mitigation ratio,    |
//|     yang menjadi milik Engine masing-masing di Phase 07).               |
//|                                                                         |
//| Catatan Ketergantungan Spek :                                           |
//|     Sama seperti TA_StringUtil.mqh (lihat catatan di file tersebut),    |
//|     signature fungsi di sini disusun dari kebutuhan umum Framework,     |
//|     bukan disalin dari spec teknis Utility yang lebih rinci (belum      |
//|     tersedia di workspace saat file ini dibuat).                        |
//+------------------------------------------------------------------------+
#property strict

#ifndef TA_MATHUTIL_MQH
#define TA_MATHUTIL_MQH

#include "../Common/TA_Namespace.mqh"
#include "../Types/TA_BaseTypes.mqh"

//+------------------------------------------------------------------------+
//| SECTION 1 - EPSILON DEFAULT UNTUK PERBANDINGAN DOUBLE                   |
//+------------------------------------------------------------------------+
// Epsilon generik untuk perbandingan harga/angka pecahan lintas-Layer.
// Fungsi presisi tinggi yang butuh epsilon berbeda (mis. hitungan lot
// dengan step 0.01) WAJIB mengoper parameter epsilon eksplisit, BUKAN
// mengandalkan default ini.

#define TA_MATH_EPSILON_DEFAULT  0.0000001

//+------------------------------------------------------------------------+
//| SECTION 2 - PERBANDINGAN DOUBLE AMAN (EPSILON-BASED)                    |
//+------------------------------------------------------------------------+
// Double TIDAK BOLEH dibandingkan dengan '==' / '!=' langsung (representasi
// biner floating point tidak presisi). Seluruh Module WAJIB memakai fungsi
// di bawah untuk perbandingan double (CODING_STANDARD.md Section 8 & 18 -
// hindari pola berbahaya yang tersebar/inkonsisten).

bool TA_MathIsEqual(const double a, const double b, const double epsilon = TA_MATH_EPSILON_DEFAULT)
{
   return (MathAbs(a - b) <= epsilon);
}

bool TA_MathIsZero(const double value, const double epsilon = TA_MATH_EPSILON_DEFAULT)
{
   return (MathAbs(value) <= epsilon);
}

bool TA_MathIsGreater(const double a, const double b, const double epsilon = TA_MATH_EPSILON_DEFAULT)
{
   return ((a - b) > epsilon);
}

bool TA_MathIsLess(const double a, const double b, const double epsilon = TA_MATH_EPSILON_DEFAULT)
{
   return ((b - a) > epsilon);
}

bool TA_MathIsGreaterOrEqual(const double a, const double b, const double epsilon = TA_MATH_EPSILON_DEFAULT)
{
   return (!TA_MathIsLess(a, b, epsilon));
}

bool TA_MathIsLessOrEqual(const double a, const double b, const double epsilon = TA_MATH_EPSILON_DEFAULT)
{
   return (!TA_MathIsGreater(a, b, epsilon));
}

//+------------------------------------------------------------------------+
//| SECTION 3 - CLAMP / RANGE                                               |
//+------------------------------------------------------------------------+

double TA_MathClampDouble(const double value, const double min_value, const double max_value)
{
   if(value < min_value)
      return min_value;
   if(value > max_value)
      return max_value;
   return value;
}

int TA_MathClampInt(const int value, const int min_value, const int max_value)
{
   if(value < min_value)
      return min_value;
   if(value > max_value)
      return max_value;
   return value;
}

bool TA_MathIsInRange(const double value, const double min_value, const double max_value)
{
   return (TA_MathIsGreaterOrEqual(value, min_value) && TA_MathIsLessOrEqual(value, max_value));
}

//+------------------------------------------------------------------------+
//| SECTION 4 - MIN / MAX / SIGN GENERIK                                    |
//+------------------------------------------------------------------------+
// MQL5 sudah punya MathMin/MathMax generik (template), namun keduanya
// tidak menyediakan Sign() bawaan yang konsisten untuk seluruh tipe numerik
// -- disediakan di sini agar seluruh Module memakai satu definisi yang sama
// (mis. 0 dianggap non-negative, bukan error/undefined).

int TA_MathSign(const double value, const double epsilon = TA_MATH_EPSILON_DEFAULT)
{
   if(TA_MathIsZero(value, epsilon))
      return 0;
   return (value > 0.0) ? 1 : -1;
}

//+------------------------------------------------------------------------+
//| SECTION 5 - NORMALISASI / ROUNDING                                      |
//+------------------------------------------------------------------------+

double TA_MathRoundToDigits(const double value, const int digits)
{
   return NormalizeDouble(value, digits);
}

// Membulatkan value ke kelipatan step terdekat (mis. Lot Step 0.01,
// Price Step / Tick Size). step <= 0 dianggap invalid, value dikembalikan
// apa adanya (fail-safe, bukan fail-fatal, sesuai D-level Utility generik
// yang tidak mengenal Error System penuh - baru hadir di Task 106).
double TA_MathRoundToStep(const double value, const double step)
{
   if(TA_MathIsLessOrEqual(step, 0.0))
      return value;

   double steps = MathRound(value / step);
   return (steps * step);
}

//+------------------------------------------------------------------------+
//| SECTION 6 - INTERPOLASI                                                 |
//+------------------------------------------------------------------------+

double TA_MathLerp(const double a, const double b, const double t)
{
   double clamped_t = TA_MathClampDouble(t, 0.0, 1.0);
   return (a + ((b - a) * clamped_t));
}

// Persentase 'part' terhadap 'whole'. whole == 0 dikembalikan 0.0
// (fail-safe, menghindari divide-by-zero pada hot path OnTick - D9).
double TA_MathPercentage(const double part, const double whole)
{
   if(TA_MathIsZero(whole))
      return 0.0;
   return ((part / whole) * 100.0);
}

#endif // TA_MATHUTIL_MQH
