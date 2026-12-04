"""ЛР 30 КС, вариант 2: топология и настройки из .pkt ЛР 24 Дениса (PT 7.3).
PC0, PC1 - Switch0 - Switch1 - Server0, Server1 (как рисунок 2 методички)."""
import sys, copy
import xml.etree.ElementTree as ET
sys.path.insert(0, __file__.rsplit("/", 1)[0])
import pkt

src, dst, xml_out = sys.argv[1:4]
root = ET.fromstring(pkt.decrypt(open(src, "rb").read()))
net = root.find("NETWORK")
devs = net.find("DEVICES")
links = net.find("LINKS")

KEEP = {"Switch0", "Switch1", "PC0", "PC1", "Server0", "Server1", "Power Distribution Device0"}
byname, ref2name = {}, {}
for d in list(devs):
    e = d.find("ENGINE")
    nm = e.find("NAME").text
    ref2name[e.find("SAVE_REF_ID").text] = nm
    byname[nm] = d
removed_uuid = set()
for nm, d in list(byname.items()):
    if nm not in KEEP:
        removed_uuid.add(d.find("WORKSPACE/PHYSICAL").text.split(",")[-1])
        devs.remove(d)
        del byname[nm]
assert set(byname) == KEEP, byname.keys()

# связи: собрать адреса портов из старых связей, потом оставить нужные
def ends(l):
    c = l.find("CABLE"); ps = c.findall("PORT")
    return c, (ref2name[c.find("FROM").text], ps[0].text), (ref2name[c.find("TO").text], ps[1].text)
port_mem = {}
for l in links:
    c, a, b = ends(l)
    port_mem[a] = c.find("FROM_PORT_MEM_ADDR").text
    port_mem[b] = c.find("TO_PORT_MEM_ADDR").text
template = None
for l in list(links):
    c, a, b = ends(l)
    if {a[0], b[0]} == {"R1", "R2"}:
        template = l  # перекрёстный кабель - образец для Switch0-Switch1
    links.remove(l)

def dev_addr(nm): return byname[nm].find("WORKSPACE/LOGICAL/DEV_ADDR").text
def ref(nm): return byname[nm].find("ENGINE/SAVE_REF_ID").text
def straight():
    for l in root.find("NETWORK/LINKS") if False else []:
        pass
def mk(a, b, cross):
    l = copy.deepcopy(template)
    c = l.find("CABLE"); ps = c.findall("PORT")
    c.find("FROM").text, ps[0].text = ref(a[0]), a[1]
    c.find("TO").text, ps[1].text = ref(b[0]), b[1]
    c.find("FROM_DEVICE_MEM_ADDR").text = dev_addr(a[0])
    c.find("TO_DEVICE_MEM_ADDR").text = dev_addr(b[0])
    c.find("FROM_PORT_MEM_ADDR").text = port_mem[a]
    c.find("TO_PORT_MEM_ADDR").text = port_mem[b]
    c.findall("TYPE")[-1].text = "eCrossOver" if cross else "eStraightThrough"
    links.append(l)

mk(("Switch0", "FastEthernet0/2"), ("PC0", "FastEthernet0"), False)
mk(("Switch0", "FastEthernet0/3"), ("PC1", "FastEthernet0"), False)
mk(("Switch0", "FastEthernet0/1"), ("Switch1", "FastEthernet0/1"), True)
mk(("Switch1", "FastEthernet0/2"), ("Server0", "FastEthernet0"), False)
mk(("Switch1", "FastEthernet0/6"), ("Server1", "FastEthernet0"), False)
# порт сервера Server0 раньше был на Switch0 Fa0/6: адрес порта сервера тот же
# (port_mem[("Server0","FastEthernet0")] взят из старой связи)

# физическое рабочее пространство: убрать узлы удалённых устройств
def prune(parent):
    for ch in list(parent):
        if ch.tag == "NODE":
            u = ch.find("UUID_STR")
            if u is not None and u.text in removed_uuid:
                parent.remove(ch); continue
        prune(ch)
prune(root.find("PHYSICALWORKSPACE"))
# надписи на логической схеме остались от ЛР 24 (адреса маршрутизаторов, описание ЛР 24) - убрать
notes = root.find("PHYSICALWORKSPACE/NOTES")
for n in list(notes):
    notes.remove(n)

def put(parent, tag, text):
    el = parent.find(tag)
    assert el is not None, tag
    el.text = text

MASK, DNS = "255.255.0.0", "185.48.0.50"
HOSTS = {"PC0": "185.48.0.12", "PC1": "185.48.0.13", "Server0": "185.48.0.50", "Server1": "185.48.0.10"}
POS = {"PC0": (250, 150), "PC1": (250, 370), "Switch0": (440, 260), "Switch1": (640, 260),
       "Server0": (830, 150), "Server1": (830, 370)}
for nm, (x, y) in POS.items():
    lw = byname[nm].find("WORKSPACE/LOGICAL")
    put(lw, "X", str(x)); put(lw, "Y", str(y))

for nm, ip in HOSTS.items():
    e = byname[nm].find("ENGINE")
    ports = [p for p in e.iter("PORT") if p.findtext("TYPE") == "eCopperFastEthernet"]
    assert len(ports) == 1, (nm, len(ports))
    p = ports[0]
    put(p, "IP", ip); put(p, "SUBNET", MASK); put(p, "PORT_GATEWAY", "0.0.0.0"); put(p, "PORT_DNS", DNS)
    put(p, "PORT_DHCP_ENABLE", "false")
    put(e, "GATEWAY", "0.0.0.0")
    put(e.find("DNS_CLIENT"), "SERVER_IP", DNS)
    for dh in e.iter("DHCP_SERVER"):
        put(dh, "ENABLED", "0")
        for pool in dh.iter("POOL"):  # пул остался от ЛР 24 (192.168.x) - служба выключена, адреса варианта 2
            for t, v in (("NETWORK", "185.48.0.0"), ("MASK", MASK), ("DEFAULT_ROUTER", "0.0.0.0"),
                         ("START_IP", "185.48.0.100"), ("END_IP", "185.48.0.199"), ("DNS_SERVER", DNS),
                         ("MAX_USERS", "100")):
                put(pool, t, v)

def email_client(nm, user, domain):
    ec = byname[nm].find("ENGINE/EMAIL_CLIENT")
    for t, v in (("ENABLED", "1"), ("NAME", user), ("MAIL_ID", f"{user}@{domain}"), ("POP3_SERVER", domain),
                 ("SMTP_SERVER", domain), ("USER", user), ("PASSWORD", user), ("NO_OF_MAILS", "0")):
        put(ec, t, v)
email_client("PC0", "user1", "server.ru")
email_client("PC1", "user2", "mail.ru")
for nm in ("Server0", "Server1"):
    ec = byname[nm].find("ENGINE/EMAIL_CLIENT")
    for ch in ec: ch.text = "0" if ch.tag in ("ENABLED", "NO_OF_MAILS") else None

def email_server(nm, user, domain):
    es = byname[nm].find("ENGINE/EMAIL_SERVER")
    for ch in list(es): es.remove(ch)
    for t, v in (("SMTP_ENABLED", "1"), ("SMTP_DOMAIN", domain), ("POP3_ENABLED", "1"), ("FORWARD_MAIL", "0"),
                 ("NO_OF_USERS", "1"), ("USER0", user), ("PASSWORD0", user), ("NO_OF_MAILS0", "0")):
        ET.SubElement(es, t).text = v
email_server("Server0", "user1", "server.ru")
email_server("Server1", "user2", "mail.ru")

def dns(nm, recs):
    ds = byname[nm].find("ENGINE/DNS_SERVER")
    put(ds, "ENABLED", "1" if recs else "0")
    db = ds.find("NAMESERVER-DATABASE")
    for ch in list(db): db.remove(ch)
    for name, ip in recs:
        rr = ET.SubElement(db, "RESOURCE-RECORD")
        for t, v in (("TYPE", "A-REC"), ("NAME", name), ("TTL", "86400"), ("IPADDRESS", ip)):
            ET.SubElement(rr, t).text = v
dns("Server0", [("mail.ru", "185.48.0.10"), ("server.ru", "185.48.0.50")])
dns("Server1", [])

xml = ET.tostring(root, encoding="unicode").encode("utf-8")
open(xml_out, "wb").write(xml)
data = pkt.encrypt(xml)
assert pkt.decrypt(data) == xml
open(dst, "wb").write(data)
print("ok", len(xml), len(data))
