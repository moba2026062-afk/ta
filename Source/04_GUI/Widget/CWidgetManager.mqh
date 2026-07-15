//+------------------------------------------------------------------------+
//| TradeAssistant Framework                                                |
//+------------------------------------------------------------------------+
//| File     : CWidgetManager.mqh                                           |
//| Module   : 04_GUI/Widget                                                |
//| Task     : 302 - Widget Base                                            |
//| Purpose  : Implementasi konkrit Widget Manager (CWidgetManager)         |
//|            yang mengelola daur hidup, pencarian cepat, dan hierarki     |
//|            seluruh UIControl aktif.                                     |
//| Version  : 1.0                                                          |
//| Status   : IMPLEMENTATION                                               |
//+------------------------------------------------------------------------+
#property strict

#ifndef TA_CWIDGET_MANAGER_MQH
#define TA_CWIDGET_MANAGER_MQH

#include "IWidgetManager.mqh"
#include "../../00_Foundation/Constants/TA_GlobalConstant.mqh"

class CWidgetManager : public CBaseObject, public IWidgetManager
{
private:
   bool        m_is_ready;
   UIControl*  m_widgets[];

public:
   CWidgetManager()
   {
      m_is_ready = false;
   }

   ~CWidgetManager()
   {
      Shutdown();
   }

   // Lifecycle
   virtual bool Init()
   {
      if(m_is_ready)
         return true;

      ArrayResize(m_widgets, 0);
      m_is_ready = true;
      return true;
   }

   virtual void Shutdown()
   {
      if(!m_is_ready)
         return;

      int size = ArraySize(m_widgets);
      for(int i = 0; i < size; i++)
      {
         if(m_widgets[i] != NULL)
         {
            // Menghancurkan instansi widget secara aman
            delete m_widgets[i];
            m_widgets[i] = NULL;
         }
      }
      ArrayResize(m_widgets, 0);
      m_is_ready = false;
   }

   virtual bool IsReady() const { return m_is_ready; }

   // Widget Operations
   virtual bool RegisterWidget(UIControl* widget)
   {
      if(!m_is_ready || widget == NULL)
         return false;

      TAObjectId widget_id = widget.GetId();
      if(widget_id == TA_INVALID_OBJECT_ID)
         return false;

      // Cek apakah widget sudah terdaftar untuk menghindari duplikasi
      if(GetWidget(widget_id) != NULL)
         return false;

      // Batasi jumlah widget demi performa (PERFORMANCE_SPEC.md)
      int size = ArraySize(m_widgets);
      if(size >= TA_LIMIT_GUI_WIDGET)
      {
         Print(TA_FRAMEWORK_PREFIX, "ERROR: Batas maksimum widget GUI terlampaui: ", TA_LIMIT_GUI_WIDGET);
         return false;
      }

      ArrayResize(m_widgets, size + 1);
      m_widgets[size] = widget;
      return true;
   }

   virtual bool UnregisterWidget(const TAObjectId widget_id)
   {
      if(!m_is_ready || widget_id == TA_INVALID_OBJECT_ID)
         return false;

      int size = ArraySize(m_widgets);
      for(int i = 0; i < size; i++)
      {
         if(m_widgets[i] != NULL && m_widgets[i].GetId() == widget_id)
         {
            // Hapus dari array dengan menggeser elemen sisa
            for(int j = i; j < size - 1; j++)
            {
               m_widgets[j] = m_widgets[j + 1];
            }
            ArrayResize(m_widgets, size - 1);
            return true;
         }
      }
      return false;
   }

   virtual UIControl* GetWidget(const TAObjectId widget_id) const
   {
      if(!m_is_ready || widget_id == TA_INVALID_OBJECT_ID)
         return NULL;

      int size = ArraySize(m_widgets);
      for(int i = 0; i < size; i++)
      {
         if(m_widgets[i] != NULL && m_widgets[i].GetId() == widget_id)
         {
            return m_widgets[i];
         }
      }
      return NULL;
   }

   virtual int GetWidgetCount() const
   {
      return ArraySize(m_widgets);
   }

   // Traversing & Hierarchy
   virtual int GetChildren(const TAObjectId parent_id, UIControl* &out_children[]) const
   {
      ArrayResize(out_children, 0);
      if(!m_is_ready)
         return 0;

      int count = 0;
      int size = ArraySize(m_widgets);
      for(int i = 0; i < size; i++)
      {
         if(m_widgets[i] != NULL && m_widgets[i].GetParentId() == parent_id)
         {
            ArrayResize(out_children, count + 1);
            out_children[count] = m_widgets[i];
            count++;
         }
      }
      return count;
   }

   // Main Event loop routing
   virtual void OnChartEvent(const int id, const long &lparam, const double &dparam, const string &sparam)
   {
      if(!m_is_ready)
         return;

      // Deteksi event mouse koordinat (CHARTEVENT_MOUSE_MOVE atau kustom klik)
      if(id == CHARTEVENT_MOUSE_MOVE || id == CHARTEVENT_CLICK)
      {
         int x = (int)lparam;
         int y = (int)dparam;

         int size = ArraySize(m_widgets);
         for(int i = 0; i < size; i++)
         {
            if(m_widgets[i] != NULL && m_widgets[i].IsVisible() && m_widgets[i].IsEnabled())
            {
               m_widgets[i].OnMouseEvent(id, x, y);
            }
         }
      }
   }

   // Update loop
   virtual void Update()
   {
      if(!m_is_ready)
         return;

      // Memperbarui keadaan seluruh widget (mis. animasi, refresh internal)
      int size = ArraySize(m_widgets);
      for(int i = 0; i < size; i++)
      {
         if(m_widgets[i] != NULL && m_widgets[i].IsVisible())
         {
            // Di sini kita bisa memanggil method update internal widget jika ada
         }
      }
   }
};

#endif // TA_CWIDGET_MANAGER_MQH
