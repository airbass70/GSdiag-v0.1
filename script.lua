-- GSdiag v0.1 - EdgeTX / Boxer telemetry diagnostic
local page, perPage = 1, 5
local sensors = {}
local function init()
  --sensors = {}
  local first = getFieldInfo("1RSS")
  for i = 0, 24 do
    local s = model.getSensor(i)
    if s and s.name and s.name ~= "" then
      -- EdgeTX allocates three sources per sensor: value, min, max.
      local id = first and (first.id + 3*i)
      local f = id and getFieldInfo(id)
      if not f or f.name ~= s.name then id = nil end
      sensors[#sensors+1] = {slot=i+1, name=s.name, id=id, unit=s.unit}
    end
  end
end
local function run(event)
  local pages = math.max(1, math.ceil(#sensors/perPage))
  if event == EVT_ROT_RIGHT then page = page % pages + 1
  elseif event == EVT_ROT_LEFT then page = (page-2) % pages + 1
  elseif event == EVT_VIRTUAL_EXIT then return 1 end
  lcd.clear()
  lcd.drawText(0,0,"GS DIAG "..page.."/"..pages,INVERS)
  local gps = nil
  for row=0,perPage-1 do
    local s = sensors[(page-1)*perPage+row+1]
    if s then
      local y = 9+row*8
      local v, current
      if s.id then
        if getSourceValue then v,current = getSourceValue(s.id)
        else v = getValue(s.id) end
      end
      local str
      if not s.id then str="NO ID"
      elseif v == nil then str="---"
      elseif type(v)=="table" then
        str="TABLE"
        if v.lat and v.lon then gps=v; str="GPS" end
      else str=tostring(v) end
      if current == false and v ~= nil then str="*"..str end
      lcd.drawText(0,y,string.format("%02d %s",s.slot,s.name),SMLSIZE)
      lcd.drawText(43,y,str,SMLSIZE)
      if s.id then lcd.drawText(127,y,tostring(s.id),SMLSIZE+RIGHT) end
    end
  end
  if gps then
    lcd.drawText(0,49,string.format("Lat %.6f",gps.lat),SMLSIZE)
    lcd.drawText(0,56,string.format("Lon %.6f",gps.lon),SMLSIZE)
  else
    lcd.drawText(0,55,"* stale   right: ID",SMLSIZE)
  end
  return 0
end
return {init=init,run=run}
