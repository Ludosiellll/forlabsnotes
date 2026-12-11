import os
from PIL import Image
S = '/tmp/claude-0/s/415674455710/scratchpad/subd/'
SH = S + 'shots/'
DLG = (400, 240, 1025, 705)
TOP = (0, 0, 1426, 420)
FULL = None
def sh(b): return (300, 96, 1380, b)
FIG = {
 27: [('004_msi_start/i01_welcome', None), ('006_license/i03_setup_type', None), ('008_service/i04_service', None),
      ('008_service/i05_compass', None), ('009_install/i08_finish', None), ('016_act/c02_newconn', (470, 236, 1450, 790)),
      ('017_connect/c03_connected', (0, 0, 1426, 560)), ('012_services/s01_services', (120, 105, 870, 560)),
      ('026_hidden/c09_dbs', (0, 0, 1426, 400)), ('028_about/c11_about', None), ('029_sysinfo/c12_about_windows', None)],
 28: [('037_redo28/d01_createdb', (400, 225, 1025, 720)), ('037_redo28/d02b_dblist', TOP),
      ('037_redo28/d03_mongosh_demo', sh(580)), ('038_task28_2/d04_mongosh_variant', sh(540))],
 29: [('048_int32/e05_form_filled', DLG), ('048_int32/e06_toyota', TOP), ('049_bmw/e07_json', DLG),
      ('051_expand/e09_cars_expanded', (0, 0, 1426, 660)),
      ('052_doc1/f01_form1', DLG), ('053_doc23/f02_form2', DLG), ('053_doc23/f03_form3', DLG),
      ('054_json2/f04_json1', DLG), ('054_json2/f05_json2', DLG), ('054_json2/f07_table', (0, 0, 1426, 540)),
      ('055_lr30a/f08_list_bottom', FULL)],
 30: [('055_lr30a/g01_dept_json', DLG), ('055_lr30a/g02_dept', TOP), ('056_staff/g03_staff_insert', DLG),
      ('056_staff/g04_staff', TOP), ('057_schema/g05_schema', FULL), ('058_lr30b/h01_embedded_insert', DLG),
      ('058_lr30b/h02_embedded', FULL), ('059_lr30c/h03_customer_json', DLG), ('059_lr30c/h04_customer', TOP),
      ('059_lr30c/h05_sale_insert', DLG), ('059_lr30c/h06_sale', TOP), ('059_lr30c/h07_schema', FULL)],
 31: [('062_crud/k01_find_text', sh(345)), ('062_crud/k02_find_gt_lt', sh(490)),
      ('062_crud/k03_update', sh(535)), ('062_crud/k04_delete', sh(465))],
}
for n, figs in FIG.items():
    d = S + 'lr%d/' % n; os.makedirs(d, exist_ok=True)
    for i, (src, box) in enumerate(figs, 1):
        im = Image.open(SH + src + '.png').convert('RGB')
        if box: im = im.crop(box)
        im.save(d + 'Рисунок_%d.png' % i)
    print(n, len(figs))
