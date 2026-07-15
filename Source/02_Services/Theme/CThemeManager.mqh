//+------------------------------------------------------------------------+
//| TradeAssistant Framework                                                |
//+------------------------------------------------------------------------+
//| File     : CThemeManager.mqh                                            |
//| Module   : 02_Services/Theme                                            |
//| Task     : 209 - Theme Manager                                          |
//| Purpose  : Implementasi konkrit Theme Manager (CThemeManager)           |
//|            dengan pemetaan Style Token dan notifikasi perubahan tema.   |
//| Version  : 1.0                                                          |
//| Status   : IMPLEMENTATION                                               |
//+------------------------------------------------------------------------+
#property strict

#ifndef TA_CTHEME_MANAGER_MQH
#define TA_CTHEME_MANAGER_MQH

#include "IThemeManager.mqh"
#include "../EventBus/IEventBus.mqh"
#include "../ServiceContainer/CServiceContainer.mqh"

struct SStyleToken
{
   string name;
   color  dark_color;
   color  light_color;
};

class CThemeManager : public CBaseObject, public IThemeManager
{
private:
   bool         m_is_ready;
   string       m_active_theme;
   SStyleToken  m_tokens[];

   // Mendaftarkan token warna default secara terpusat
   void RegisterToken(const string name, const color dark, const color light)
   {
      int size = ArraySize(m_tokens);
      for(int i = 0; i < size; i++)
      {
         if(m_tokens[i].name == name)
         {
            m_tokens[i].dark_color  = dark;
            m_tokens[i].light_color = light;
            return;
         }
      }
      ArrayResize(m_tokens, size + 1);
      m_tokens[size].name        = name;
      m_tokens[size].dark_color  = dark;
      m_tokens[size].light_color = light;
   }

   // Memuat daftar token warna standar
   void LoadDefaultTokens()
   {
      ArrayResize(m_tokens, 0);
      RegisterToken("COLOR_BG",             C'20,20,20',   C'240,240,240'); // Latar belakang utama
      RegisterToken("COLOR_PANEL",          C'30,30,30',   C'255,255,255'); // Latar panel widget
      RegisterToken("COLOR_TEXT_PRIMARY",   C'240,240,240', C'10,10,10');   // Teks utama
      RegisterToken("COLOR_TEXT_SECONDARY", C'150,150,150', C'100,100,100'); // Teks sekunder
      RegisterToken("COLOR_BORDER",         C'50,50,50',   C'200,200,200'); // Batas garis (border)
      RegisterToken("COLOR_ACCENT",         C'255,150,0',  C'0,120,240');   // Aksen oranye/biru
      RegisterToken("COLOR_ZONES_BULLISH",  C'0,100,0',    C'200,255,200'); // Zona SMC Bullish
      RegisterToken("COLOR_ZONES_BEARISH",  C'100,0,0',    C'255,200,200'); // Zona SMC Bearish
   }

   // Menerbitkan event perubahan tema
   void PublishThemeChangedEvent(const string theme_name)
   {
      IEventBus *event_bus = CServiceContainer::Resolve<IEventBus>();
      if(event_bus != NULL && event_bus.IsReady())
      {
         CEvent *event = new CEvent("EVT_THEME_CHANGED", TA_EVENT_PRIORITY_NORMAL, "ThemeManager");
         event_bus.Publish(event);
      }
   }

public:
   CThemeManager()
   {
      m_is_ready = false;
      m_active_theme = "Dark";
   }

   ~CThemeManager()
   {
      Shutdown();
   }

   // Lifecycle
   virtual bool Init()
   {
      if(m_is_ready)
         return true;

      m_active_theme = "Dark";
      LoadDefaultTokens();

      m_is_ready = true;
      return true;
   }

   virtual void Shutdown()
   {
      if(!m_is_ready)
         return;

      ArrayResize(m_tokens, 0);
      m_is_ready = false;
   }

   virtual bool IsReady() const { return m_is_ready; }

   // Theme Operations
   virtual string GetActiveTheme() const
   {
      return m_active_theme;
   }

   virtual bool SetActiveTheme(const string theme_name)
   {
      if(!m_is_ready)
         return false;
      if(theme_name != "Dark" && theme_name != "Light")
      {
         Print(TA_FRAMEWORK_PREFIX, "ERROR: Tema tidak didukung: ", theme_name);
         return false;
      }

      if(m_active_theme == theme_name)
         return true;

      m_active_theme = theme_name;
      Print(TA_FRAMEWORK_PREFIX, "SUCCESS: Tema aktif beralih ke: ", theme_name);

      // Terbitkan event perubahan tema
      PublishThemeChangedEvent(theme_name);

      return true;
   }

   virtual bool GetColorToken(const string token_name, color &out_color) const
   {
      if(!m_is_ready)
         return false;

      int size = ArraySize(m_tokens);
      for(int i = 0; i < size; i++)
      {
         if(m_tokens[i].name == token_name)
         {
            if(m_active_theme == "Light")
               out_color = m_tokens[i].light_color;
            else
               out_color = m_tokens[i].dark_color;
            return true;
         }
      }

      Print(TA_FRAMEWORK_PREFIX, "WARNING: Style token tidak ditemukan: ", token_name);
      return false;
   }

   virtual void ResetToDefault()
   {
      m_active_theme = "Dark";
      LoadDefaultTokens();
   }
};

#endif // TA_CTHEME_MANAGER_MQH
