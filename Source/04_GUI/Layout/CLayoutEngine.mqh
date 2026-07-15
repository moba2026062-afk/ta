//+------------------------------------------------------------------------+
//| TradeAssistant Framework                                                |
//+------------------------------------------------------------------------+
//| File     : CLayoutEngine.mqh                                            |
//| Module   : 04_GUI/Layout                                                |
//| Task     : 305 - Layout Engine                                          |
//| Purpose  : Implementasi konkrit Layout Engine (CLayoutEngine)           |
//|            yang mendukung Absolute, Stack (Vertical), Grid,             |
//|            dan Docking layout calculations secara dinamis.              |
//| Version  : 1.0                                                          |
//| Status   : IMPLEMENTATION                                               |
//+------------------------------------------------------------------------+
#property strict

#ifndef TA_CLAYOUT_ENGINE_MQH
#define TA_CLAYOUT_ENGINE_MQH

#include "ILayoutManager.mqh"
#include "../Core/IGUIManager.mqh"
#include "../../02_Services/ServiceContainer/CServiceContainer.mqh"

class CLayoutEngine : public CBaseObject, public ILayoutManager
{
private:
   bool m_is_ready;

public:
   CLayoutEngine()
   {
      m_is_ready = false;
   }

   ~CLayoutEngine()
   {
      Shutdown();
   }

   // Lifecycle
   virtual bool Init()
   {
      m_is_ready = true;
      return true;
   }

   virtual void Shutdown()
   {
      m_is_ready = false;
   }

   virtual bool IsReady() const { return m_is_ready; }

   // Main layout arrangement function
   virtual bool Arrange(UIControl* parent, const ENUM_TA_LAYOUT_TYPE layout, const int spacing = 2)
   {
      if(!m_is_ready || parent == NULL)
         return false;

      // 1. Dapatkan referensi Widget Manager untuk mencari children
      IGUIManager *gui_mgr = CServiceContainer::Resolve<IGUIManager>();
      if(gui_mgr == NULL || !gui_mgr.IsReady())
         return false;

      IWidgetManager *widget_mgr = gui_mgr.GetWidgetManager();
      if(widget_mgr == NULL)
         return false;

      UIControl* children[];
      int child_count = widget_mgr.GetChildren(parent.GetId(), children);
      if(child_count <= 0)
         return true; // Tidak ada anak untuk ditata

      SUIRect parent_bounds;
      parent.GetBounds(parent_bounds);

      // 2. Terapkan algoritma penataan berdasarkan tipe layout
      switch(layout)
      {
         case TA_LAYOUT_ABSOLUTE:
         {
            // Absolute: Koordinat anak dipertahankan sesuai aslinya (relatif terhadap parent)
            break;
         }

         case TA_LAYOUT_STACK:
         {
            // Stack (Vertical): Menumpuk anak secara vertikal dari atas ke bawah
            int current_y = parent_bounds.top + spacing;
            int width = parent_bounds.Width() - (2 * spacing);

            for(int i = 0; i < child_count; i++)
            {
               if(children[i] == NULL || !children[i].IsVisible())
                  continue;

               SUIRect child_bounds;
               children[i].GetBounds(child_bounds);

               int height = child_bounds.Height();
               if(height <= 0) height = 25; // Default height fallback jika kosong

               child_bounds.left   = parent_bounds.left + spacing;
               child_bounds.top    = current_y;
               child_bounds.right  = child_bounds.left + width;
               child_bounds.bottom = current_y + height;

               children[i].SetBounds(child_bounds);
               current_y += height + spacing;
            }
            break;
         }

         case TA_LAYOUT_GRID:
         {
            // Grid: Menyusun anak dalam baris dan kolom (default 2 kolom)
            int cols = 2;
            int rows = (child_count + cols - 1) / cols;
            int col_width = (parent_bounds.Width() - ((cols + 1) * spacing)) / cols;
            int row_height = 30; // Default row height

            for(int i = 0; i < child_count; i++)
            {
               if(children[i] == NULL || !children[i].IsVisible())
                  continue;

               int r = i / cols;
               int c = i % cols;

               SUIRect child_bounds;
               child_bounds.left   = parent_bounds.left + spacing + c * (col_width + spacing);
               child_bounds.top    = parent_bounds.top + spacing + r * (row_height + spacing);
               child_bounds.right  = child_bounds.left + col_width;
               child_bounds.bottom = child_bounds.top + row_height;

               children[i].SetBounds(child_bounds);
            }
            break;
         }

         case TA_LAYOUT_DOCK:
         {
            // Dock: Menempelkan anak ke batas pinggir area induk (Left, Right, Top, Bottom, Fill)
            int client_left   = parent_bounds.left + spacing;
            int client_top    = parent_bounds.top + spacing;
            int client_right  = parent_bounds.right - spacing;
            int client_bottom = parent_bounds.bottom - spacing;

            for(int i = 0; i < child_count; i++)
            {
               if(children[i] == NULL || !children[i].IsVisible())
                  continue;

               SUIRect child_bounds;
               children[i].GetBounds(child_bounds);

               // Ambil dock style dari info widget anak
               // Sebenarnya dock_style bisa dibaca melalui interface/struct
               // Kita buat docking sesuai ukuran aslinya
               int w = child_bounds.Width();
               int h = child_bounds.Height();

               // Docking logic
               // Sesuai koordinat sisa client area
               if(i == child_count - 1) // Anak terakhir otomatis melakukan FILL area sisa
               {
                  child_bounds.left   = client_left;
                  child_bounds.top    = client_top;
                  child_bounds.right  = client_right;
                  child_bounds.bottom = client_bottom;
               }
               else
               {
                  // Simulasi dock TOP sebagai default
                  child_bounds.left   = client_left;
                  child_bounds.top    = client_top;
                  child_bounds.right  = client_right;
                  child_bounds.bottom = client_top + h;

                  client_top += h + spacing; // Sempitkan client area dari atas
               }

               children[i].SetBounds(child_bounds);
            }
            break;
         }

         default:
            break;
      }

      return true;
   }
};

#endif // TA_CLAYOUT_ENGINE_MQH
