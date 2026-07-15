//+------------------------------------------------------------------------+
//| TradeAssistant Framework                                                |
//+------------------------------------------------------------------------+
//| File     : UIControl.mqh                                                |
//| Module   : 04_GUI/Widget                                                |
//| Task     : 302 - Widget Base                                            |
//| Purpose  : Kelas dasar seluruh kontrol GUI (UIControl) yang mendukung   |
//|            binding SWidgetInfo, registrasi ke Object Registry,           |
//|            dan penanganan status interaksi dasar.                       |
//| Version  : 1.0                                                          |
//| Status   : IMPLEMENTATION                                               |
//+------------------------------------------------------------------------+
#property strict

#ifndef TA_UI_CONTROL_MQH
#define TA_UI_CONTROL_MQH

#include "../Core/GUITypes.mqh"
#include "../../02_Services/Registry/IObjectRegistry.mqh"
#include "../../02_Services/ServiceContainer/CServiceContainer.mqh"

class UIControl : public CBaseObject
{
protected:
   SWidgetInfo m_info;

public:
   UIControl()
   {
      m_info.Reset();
   }

   virtual ~UIControl()
   {
      // Melakukan unregistrasi dari Object Registry saat kontrol dihancurkan
      IObjectRegistry *registry = CServiceContainer::Resolve<IObjectRegistry>();
      if(registry != NULL && registry.IsReady() && m_info.widget_id != TA_INVALID_OBJECT_ID)
      {
         registry.UnregisterObject(m_info.widget_id, "GUI_Framework");
      }
   }

   // Metode pembentukan kontrol utama (UIControl Base Creator)
   virtual bool Create(const TAObjectId widget_id, const string name, const int type, const TAObjectId parent_id, const int left, const int top, const int right, const int bottom)
   {
      m_info.Reset();
      m_info.widget_id = widget_id;
      m_info.name = name;
      m_info.type = type;
      m_info.parent_id = parent_id;
      m_info.bounds.left = left;
      m_info.bounds.top = top;
      m_info.bounds.right = right;
      m_info.bounds.bottom = bottom;
      m_info.enabled = true;
      m_info.state = TA_UI_STATE_NORMAL;

      // Rule 9: Wajib mendaftarkan diri ke Object Registry sebagai GUI Object
      IObjectRegistry *registry = CServiceContainer::Resolve<IObjectRegistry>();
      if(registry != NULL && registry.IsReady())
      {
         SObjectInfo obj;
         obj.Reset();
         obj.object_id = widget_id;
         obj.object_name = name;
         obj.object_type = TA_OBJECT_TYPE_GUI;
         obj.owner_module = "GUI_Framework";
         obj.layer = TA_LAYER_GUI;
         obj.visible = true;
         obj.enabled = true;
         obj.locked = false;
         obj.selected = false;
         obj.created_time = TimeCurrent();
         obj.modified_time = TimeCurrent();

         if(!registry.RegisterObject(obj))
         {
            Print(TA_FRAMEWORK_PREFIX, "ERROR: UIControl gagal mendaftarkan diri ke Object Registry. ID: ", widget_id);
            return false;
         }
      }
      else
      {
         Print(TA_FRAMEWORK_PREFIX, "WARNING: Object Registry tidak tersedia saat pembentukan UIControl. ID: ", widget_id);
      }

      return true;
   }

   // Getters & Setters untuk Widget Info dasar
   TAObjectId GetId() const { return m_info.widget_id; }
   string     GetName() const { return m_info.name; }
   int        GetType() const { return m_info.type; }
   TAObjectId GetParentId() const { return m_info.parent_id; }
   void       SetParentId(const TAObjectId parent_id) { m_info.parent_id = parent_id; }

   void GetBounds(SUIRect &out_bounds) const { out_bounds = m_info.bounds; }
   void SetBounds(const SUIRect &bounds)     { m_info.bounds = bounds; }

   bool IsEnabled() const { return m_info.enabled; }
   void SetEnabled(bool enabled)
   {
      m_info.enabled = enabled;
      m_info.state = enabled ? TA_UI_STATE_NORMAL : TA_UI_STATE_DISABLED;
   }

   ENUM_TA_UI_STATE GetState() const { return m_info.state; }
   void SetState(ENUM_TA_UI_STATE state) { m_info.state = state; }

   // Field manajemen dinamis yang WAJIB dibaca dari Object Registry
   bool IsVisible() const
   {
      IObjectRegistry *registry = CServiceContainer::Resolve<IObjectRegistry>();
      if(registry != NULL && registry.IsReady())
      {
         SObjectInfo obj;
         if(registry.GetObject(m_info.widget_id, obj))
            return obj.visible;
      }
      return true;
   }

   void SetVisible(bool visible)
   {
      IObjectRegistry *registry = CServiceContainer::Resolve<IObjectRegistry>();
      if(registry != NULL && registry.IsReady())
      {
         SObjectInfo obj;
         if(registry.GetObject(m_info.widget_id, obj))
         {
            obj.visible = visible;
            obj.modified_time = TimeCurrent();
            registry.UpdateObject(obj);
         }
      }
   }

   bool IsSelected() const
   {
      IObjectRegistry *registry = CServiceContainer::Resolve<IObjectRegistry>();
      if(registry != NULL && registry.IsReady())
      {
         SObjectInfo obj;
         if(registry.GetObject(m_info.widget_id, obj))
            return obj.selected;
      }
      return false;
   }

   void SetSelected(bool selected)
   {
      IObjectRegistry *registry = CServiceContainer::Resolve<IObjectRegistry>();
      if(registry != NULL && registry.IsReady())
      {
         SObjectInfo obj;
         if(registry.GetObject(m_info.widget_id, obj))
         {
            obj.selected = selected;
            obj.modified_time = TimeCurrent();
            registry.UpdateObject(obj);
         }
      }
   }

   bool IsLocked() const
   {
      IObjectRegistry *registry = CServiceContainer::Resolve<IObjectRegistry>();
      if(registry != NULL && registry.IsReady())
      {
         SObjectInfo obj;
         if(registry.GetObject(m_info.widget_id, obj))
            return obj.locked;
      }
      return false;
   }

   void SetLocked(bool locked)
   {
      IObjectRegistry *registry = CServiceContainer::Resolve<IObjectRegistry>();
      if(registry != NULL && registry.IsReady())
      {
         SObjectInfo obj;
         if(registry.GetObject(m_info.widget_id, obj))
         {
            obj.locked = locked;
            obj.modified_time = TimeCurrent();
            registry.UpdateObject(obj);
         }
      }
   }

   // Metode pemrosesan interaksi mouse dasar
   virtual void OnMouseEvent(const int event_type, const int x, const int y)
   {
      if(!m_info.enabled)
         return;

      bool inside = m_info.bounds.Contains(x, y);

      if(inside)
      {
         if(!m_info.hovered)
         {
            m_info.hovered = true;
            if(m_info.state == TA_UI_STATE_NORMAL)
               m_info.state = TA_UI_STATE_HOVER;
         }

         if(event_type == CHARTEVENT_CLICK)
         {
            m_info.state = TA_UI_STATE_PRESSED;
         }
      }
      else
      {
         if(m_info.hovered)
         {
            m_info.hovered = false;
            m_info.state = TA_UI_STATE_NORMAL;
         }
      }
   }
};

#endif // TA_UI_CONTROL_MQH
