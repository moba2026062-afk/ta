//+------------------------------------------------------------------------+
//| TradeAssistant Framework                                                |
//+------------------------------------------------------------------------+
//| File     : IThemeManager.mqh                                            |
//| Module   : 02_Services/Theme                                            |
//| Task     : 209 - Theme Manager                                          |
//| Purpose  : Interface resmi Theme Manager (IThemeManager)                |
//| Version  : 1.0                                                          |
//| Status   : IMPLEMENTATION                                               |
//+------------------------------------------------------------------------+
#property strict

#ifndef TA_ITHEME_MANAGER_MQH
#define TA_ITHEME_MANAGER_MQH

#include "../../00_Foundation/Common/TA_Namespace.mqh"

interface IThemeManager
{
   // Lifecycle
   bool Init();
   void Shutdown();
   bool IsReady() const;

   // Theme Operations
   string GetActiveTheme() const;
   bool   SetActiveTheme(const string theme_name);

   bool   GetColorToken(const string token_name, color &out_color) const;
   void   ResetToDefault();
};

#endif // TA_ITHEME_MANAGER_MQH
