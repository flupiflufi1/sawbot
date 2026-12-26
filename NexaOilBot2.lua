script_author('Nexa')
script_version('3.5.19')
require 'lib.moonloader'
local imgui = require 'mimgui'
local encoding = require 'encoding'
encoding.default = 'CP1251'
local u8 = encoding.UTF8
local sampev = require 'lib.samp.events'
local inicfg = require 'inicfg'
local bit = require('bit')
local ffi = require('ffi')
local memory = require('memory')
local dlstatus = require('moonloader').download_status

local Tasks = { jobs = {} }
local moonWait = wait

function Tasks.start(fn, essential)
    local thread = coroutine.create(fn)
    local jobs = Tasks.jobs
    jobs[#jobs + 1] = { thread = thread, due = 0, essential = essential }
    return thread
end

local function wait(ms)
    if Tasks.running and coroutine.running() == Tasks.running then
        return coroutine.yield(ms)
    end
    return moonWait(ms)
end

function Tasks.tick()
    local jobs = Tasks.jobs
    local limit = #jobs
    local i = 1
    while i <= limit do
        local job = jobs[i]
        if os.clock() < job.due then
            i = i + 1
        else
            Tasks.running = job.thread
            local ok, delay = coroutine.resume(job.thread)
            Tasks.running = nil
            if not ok or coroutine.status(job.thread) == 'dead' then
                table.remove(jobs, i)
                limit = limit - 1
                if not ok then
                    local trace = debug.traceback(job.thread, tostring(delay))
                    if job.essential then error(trace, 0) end
                    print('[NexaOilBot] task: ' .. trace)
                end
            else
                job.due = os.clock() + math.max(0, delay or 0) / 1000
                i = i + 1
            end
        end
    end
end

local LICENSE = {
    active = true,
    status = 'active',
    message = 'dev bypass',
    expires_at = nil,
    checking = false,
    script = 'NexaOilBot',
}
local LICENSE_DISABLED = true

do
local bit = require('bit')
local ffi = require('ffi')

local server_url = "http://193.232.178.130:8000"
local default_public_key = { n = "a3411b1a4dd28918c942e0af8a0affce96202180ceeafd83af1b3e11ae02a79e3b6082cc0c7a37b1de4a18b24e092d64e422776d3d61a4f83d6ffbd09a18d086b0fc503d13f9270f2582c1e4c2a9231dc447aed8382715e50abc0f7e4c40eef1fc72341f2a271730b0de598d9df547b8c376437ea838f255aad74a4966a22771e46b576d61f76c68c00be822a9ba0f945dec9ea0f1d6fa6a7cbdb063640b7d0b37a4aa0f1f20b93489537dfadba878486786b7714c6a486413808b3868c029f187c0a66b13ea7d2d8a4114b720c7fa0fbf0fb2a1987d8e5265edf278007508287af5c4b8ecbdfcd59ac1e360427d4d0392f337560071be6f90e7cffa87d42aa31fd5a7bb0344ab0ff80505e18fcc5d0ba75f08ba29c1b03c3065835eb324fc24da9267b633ff06f590d48299d402a5f27991e206bc5d615618b54617528b91f0f09a34e996c92cf0d2839b44efb1566e8b737a93abf614f0673fccb8bbbd6116476bd6091608fd1e3ed8f66a676009aa8570ba30cc9e465f6697f366e8ebec1598bf437e2c7862488ae04da658469feca07074544435a98568f58ffcb82be95a5db1cfb25adec6728a3c3640bd603244cc68b038a5f494de5f7fde8bc4992580f71d0104aec3c08e566d715461e19a90b4fb2949d0c422957235f21d1562418cc0b496bacdf9fce256659041c8d87745b4f082e804a232b4f3977ab12da392af", e = 65537 }

local band, bxor, bnot = bit.band, bit.bxor, bit.bnot
local rshift, ror, tobit = bit.rshift, bit.ror, bit.tobit
local floor, char, byte = math.floor, string.char, string.byte
local LICENSE_K = {
    0x428a2f98,0x71374491,0xb5c0fbcf,0xe9b5dba5,0x3956c25b,0x59f111f1,0x923f82a4,0xab1c5ed5,
    0xd807aa98,0x12835b01,0x243185be,0x550c7dc3,0x72be5d74,0x80deb1fe,0x9bdc06a7,0xc19bf174,
    0xe49b69c1,0xefbe4786,0x0fc19dc6,0x240ca1cc,0x2de92c6f,0x4a7484aa,0x5cb0a9dc,0x76f988da,
    0x983e5152,0xa831c66d,0xb00327c8,0xbf597fc7,0xc6e00bf3,0xd5a79147,0x06ca6351,0x14292967,
    0x27b70a85,0x2e1b2138,0x4d2c6dfc,0x53380d13,0x650a7354,0x766a0abb,0x81c2c92e,0x92722c85,
    0xa2bfe8a1,0xa81a664b,0xc24b8b70,0xc76c51a3,0xd192e819,0xd6990624,0xf40e3585,0x106aa070,
    0x19a4c116,0x1e376c08,0x2748774c,0x34b0bcb5,0x391c0cb3,0x4ed8aa4a,0x5b9cca4f,0x682e6ff3,
    0x748f82ee,0x78a5636f,0x84c87814,0x8cc70208,0x90befffa,0xa4506ceb,0xbef9a3f7,0xc67178f2
}

function license_u32(value)
    return char(band(rshift(value,24),255),band(rshift(value,16),255),band(rshift(value,8),255),band(value,255))
end

function license_hex(value)
    return (value:gsub('.', function(c) return string.format('%02x', byte(c)) end))
end

function license_unhex(value)
    assert(type(value) == 'string' and #value % 2 == 0 and not value:find('[^0-9a-fA-F]'), 'invalid hex')
    return (value:gsub('..', function(c) return char(tonumber(c,16)) end))
end

function license_sha256(message)
    local length = #message
    message = message .. char(128) .. string.rep(char(0), (55-length)%64)
        .. license_u32(floor(length/536870912)) .. license_u32((length*8)%4294967296)
    local h = {0x6a09e667,0xbb67ae85,0x3c6ef372,0xa54ff53a,0x510e527f,0x9b05688c,0x1f83d9ab,0x5be0cd19}
    for offset=1,#message,64 do
        local w = {}
        for i=0,15 do
            local a,b,c,d = byte(message,offset+i*4,offset+i*4+3)
            w[i] = tobit(a*16777216+b*65536+c*256+d)
        end
        for i=16,63 do
            local a,b = w[i-15],w[i-2]
            local s0 = bxor(ror(a,7),ror(a,18),rshift(a,3))
            local s1 = bxor(ror(b,17),ror(b,19),rshift(b,10))
            w[i] = tobit(w[i-16]+s0+w[i-7]+s1)
        end
        local a,b,c,d,e,f,g,hh = unpack(h)
        for i=0,63 do
            local s1 = bxor(ror(e,6),ror(e,11),ror(e,25))
            local ch = bxor(band(e,f),band(bnot(e),g))
            local t1 = tobit(hh+s1+ch+LICENSE_K[i+1]+w[i])
            local s0 = bxor(ror(a,2),ror(a,13),ror(a,22))
            local maj = bxor(band(a,b),band(a,c),band(b,c))
            local t2 = tobit(s0+maj)
            hh,g,f,e,d,c,b,a = g,f,e,tobit(d+t1),c,b,a,tobit(t1+t2)
        end
        local v = {a,b,c,d,e,f,g,hh}
        for i=1,8 do h[i]=tobit(h[i]+v[i]) end
    end
    local out = {}
    for i=1,8 do out[i]=license_u32(h[i]) end
    return table.concat(out)
end

function license_xor_strings(a,b)
    assert(#a == #b, 'xor size')
    local out = {}
    for i=1,#a do out[i]=char(bxor(byte(a,i),byte(b,i))) end
    return table.concat(out)
end

function license_hmac(key,message)
    if #key > 64 then key=license_sha256(key) end
    key=key..string.rep(char(0),64-#key)
    return license_sha256(license_xor_strings(key,string.rep(char(92),64))
        ..license_sha256(license_xor_strings(key,string.rep(char(54),64))..message))
end

function license_random(length)
    if ffi.os == 'Windows' then
        pcall(ffi.cdef, 'long __stdcall BCryptGenRandom(void *algorithm, unsigned char *buffer, unsigned long length, unsigned long flags);')
        local lib = ffi.load('bcrypt')
        local buffer = ffi.new('unsigned char[?]',length)
        assert(lib.BCryptGenRandom(nil,buffer,length,2) == 0, 'system RNG failed')
        return ffi.string(buffer,length)
    end
    local file = assert(io.open('/dev/urandom','rb'), 'system RNG unavailable')
    local value = file:read(length)
    file:close()
    assert(value and #value == length, 'system RNG failed')
    return value
end

local LICENSE_B = 32768

function license_limbs(data,count)
    local out = {}
    for i=1,count do out[i]=0 end
    for p=1,#data do
        local carry=byte(data,p)
        for i=1,count do
            local v=out[i]*256+carry
            out[i]=v%LICENSE_B
            carry=floor(v/LICENSE_B)
        end
        assert(carry == 0, 'integer overflow')
    end
    return out
end

function license_greater(a,b,n)
    for i=n,1,-1 do
        if a[i] ~= b[i] then return a[i] > b[i] end
    end
    return true
end

function license_subtract(a,b,n)
    local borrow=0
    for i=1,n do
        local v=a[i]-b[i]-borrow
        borrow=v < 0 and 1 or 0
        a[i]=v%LICENSE_B
    end
end

function license_mont(a,b,ctx)
    local n,mod=ctx.size,ctx.mod
    local t={}
    for i=1,2*n+2 do t[i]=0 end
    for i=1,n do
        local carry=0
        for j=1,n do
            local k=i+j-1
            local v=t[k]+a[i]*b[j]+carry
            t[k],carry=v%LICENSE_B,floor(v/LICENSE_B)
        end
        t[i+n]=carry
    end
    for i=1,n do
        local m=(t[i]*ctx.inverse)%LICENSE_B
        local carry=0
        for j=1,n do
            local k=i+j-1
            local v=t[k]+m*mod[j]+carry
            t[k],carry=v%LICENSE_B,floor(v/LICENSE_B)
        end
        local k=i+n
        while carry > 0 do
            local v=t[k]+carry
            t[k],carry=v%LICENSE_B,floor(v/LICENSE_B)
            k=k+1
        end
    end
    local out={}
    for i=1,n do out[i]=t[n+i] end
    if t[2*n+1] > 0 or license_greater(out,mod,n) then license_subtract(out,mod,n) end
    return out
end

local license_cached = {}

function license_context(hex)
    if license_cached[hex] then return license_cached[hex] end
    assert(#hex == 1024, 'RSA-4096 required')
    local n=math.ceil(#hex*4/15)
    local mod=license_limbs(license_unhex(hex),n)
    assert(mod[1]%2 == 1, 'invalid RSA modulus')
    local inv=1
    for _=1,15 do inv=(inv*(2-mod[1]*inv))%LICENSE_B end
    local r2={}
    for i=1,n do r2[i]=0 end
    r2[1]=1
    for _=1,2*n*15 do
        local carry=0
        for i=1,n do
            local v=r2[i]*2+carry
            r2[i],carry=v%LICENSE_B,floor(v/LICENSE_B)
        end
        if carry > 0 or license_greater(r2,mod,n) then license_subtract(r2,mod,n) end
    end
    local ctx={size=n,mod=mod,inverse=(-inv)%LICENSE_B,r2=r2}
    license_cached[hex]=ctx
    return ctx
end

function license_public_operation(encoded,key)
    assert(key.e == 65537, 'RSA exponent must be 65537')
    local ctx=license_context(key.n)
    local a=license_limbs(encoded,ctx.size)
    assert(not license_greater(a,ctx.mod,ctx.size), 'RSA input out of range')
    a=license_mont(a,ctx.r2,ctx)
    local result=a
    for _=1,16 do result=license_mont(result,result,ctx) end
    result=license_mont(result,a,ctx)
    local one={}
    for i=1,ctx.size do one[i]=0 end
    one[1]=1
    result=license_mont(result,one,ctx)
    local out={}
    for p=512,1,-1 do
        local carry=0
        for i=ctx.size,1,-1 do
            local v=carry*LICENSE_B+result[i]
            result[i],carry=floor(v/256),v%256
        end
        out[p]=char(carry)
    end
    return table.concat(out)
end

function license_mgf(seed,length)
    local out={}
    for i=0,math.ceil(length/32)-1 do out[#out+1]=license_sha256(seed..license_u32(i)) end
    return table.concat(out):sub(1,length)
end

function license_encrypt(message,key)
    assert(#message <= 446, 'request exceeds RSA-OAEP limit of 446 UTF-8 bytes')
    local seed=license_random(32)
    local db=license_sha256('license-v1')..string.rep(char(0),446-#message)..char(1)..message
    local masked=license_xor_strings(db,license_mgf(seed,479))
    local encoded=char(0)..license_xor_strings(seed,license_mgf(masked,32))..masked
    return license_hex(license_public_operation(encoded,key))
end

function license_equal(a,b)
    if #a ~= #b then return false end
    local difference=0
    for i=1,#a do difference=bit.bor(difference,bxor(byte(a,i),byte(b,i))) end
    return difference == 0
end

local license_cached_hwid

function get_hwid()
    if license_cached_hwid then return license_cached_hwid end
    assert(ffi.os == 'Windows', 'Automatic HWID requires Windows; pass hwid explicitly on other systems')
    ffi.cdef[[
    long __stdcall RegGetValueA(void *, const char *, const char *, unsigned long, unsigned long *, void *, unsigned long *);
    unsigned int __stdcall GetSystemWindowsDirectoryA(char *, unsigned int);
    int __stdcall GetVolumeInformationA(const char *, char *, unsigned long, unsigned long *, unsigned long *, unsigned long *, char *, unsigned long);
    ]]
    local registry = ffi.load('advapi32')
    local kernel = ffi.load('kernel32')
    local machine_guid = ffi.new('char[128]')
    local size = ffi.new('unsigned long[1]',ffi.sizeof(machine_guid))
    local machine = ffi.cast('void *',ffi.cast('intptr_t',-2147483646))
    local status = registry.RegGetValueA(machine,'SOFTWARE\\Microsoft\\Cryptography','MachineGuid',0x00010002,nil,machine_guid,size)
    assert(status == 0, 'Cannot read MachineGuid: '..tonumber(status))
    local guid = ffi.string(machine_guid):lower():gsub('[{}%-]','')
    assert(#guid == 32 and not guid:find('[^0-9a-f]') and guid ~= string.rep('0',32), 'Invalid MachineGuid')
    local directory = ffi.new('char[260]')
    local length = kernel.GetSystemWindowsDirectoryA(directory,ffi.sizeof(directory))
    assert(length > 0 and length < ffi.sizeof(directory), 'Cannot read Windows directory')
    local root = ffi.string(directory):sub(1,3)
    assert(root:match('^%a:[/\\]$'), 'Cannot identify Windows volume')
    local serial = ffi.new('unsigned long[1]')
    assert(kernel.GetVolumeInformationA(root,nil,0,serial,nil,nil,nil,0) ~= 0, 'Cannot read Windows volume serial')
    license_cached_hwid = license_hex(license_sha256('license-hwid-v1|'..guid..'|'..string.format('%08x',tonumber(serial[0]))))
    return license_cached_hwid
end

local license_http_lib, license_kernel_lib

function license_init_http()
    if license_http_lib then return end
    assert(ffi.os == 'Windows', 'Default HTTP transport requires Windows; pass options.post on other systems')
    ffi.cdef[[
    void * __stdcall WinHttpOpen(const unsigned short *, unsigned long, const unsigned short *, const unsigned short *, unsigned long);
    int __stdcall WinHttpSetTimeouts(void *, int, int, int, int);
    int __stdcall WinHttpSetOption(void *, unsigned long, void *, unsigned long);
    void * __stdcall WinHttpConnect(void *, const unsigned short *, unsigned short, unsigned long);
    void * __stdcall WinHttpOpenRequest(void *, const unsigned short *, const unsigned short *, const unsigned short *, const unsigned short *, const unsigned short **, unsigned long);
    int __stdcall WinHttpSendRequest(void *, const unsigned short *, unsigned long, void *, unsigned long, unsigned long, size_t);
    int __stdcall WinHttpReceiveResponse(void *, void *);
    int __stdcall WinHttpQueryHeaders(void *, unsigned long, const unsigned short *, void *, unsigned long *, unsigned long *);
    int __stdcall WinHttpReadData(void *, void *, unsigned long, unsigned long *);
    int __stdcall WinHttpCloseHandle(void *);
    int __stdcall MultiByteToWideChar(unsigned int, unsigned long, const char *, int, unsigned short *, int);
    ]]
    license_http_lib = ffi.load('winhttp')
    license_kernel_lib = ffi.load('kernel32')
end

function license_keep_handle(handles,handle)
    assert(handle ~= nil, 'WinHTTP handle failed')
    handles[#handles+1]=handle
    return handle
end

function license_wide(value)
    local length=license_kernel_lib.MultiByteToWideChar(65001,8,value,#value,nil,0)
    assert(length > 0, 'invalid UTF-8')
    local buffer=ffi.new('unsigned short[?]',length+1)
    assert(license_kernel_lib.MultiByteToWideChar(65001,8,value,#value,buffer,length) == length, 'UTF-8 conversion failed')
    return buffer
end

function license_http_post(url,body)
    license_init_http()
    local scheme,authority,path=url:match('^(https?)://([^/]+)(/.*)$')
    assert(scheme, 'invalid URL')
    local host,port=authority:match('^([%w%.%-]+):(%d+)$')
    if not host then host=authority end
    assert(host:match('^[%w%.%-]+$'), 'invalid host')
    port=tonumber(port) or (scheme == 'https' and 443 or 80)
    assert(port >= 1 and port <= 65535, 'invalid port')
    local handles={}
    local ok,response,status=pcall(function()
        local session=license_keep_handle(handles,license_http_lib.WinHttpOpen(license_wide('LicenseClient/1'),0,nil,nil,0))
        assert(license_http_lib.WinHttpSetTimeouts(session,5000,5000,10000,10000) ~= 0, 'timeouts failed')
        local connection=license_keep_handle(handles,license_http_lib.WinHttpConnect(session,license_wide(host),port,0))
        local request=license_keep_handle(handles,license_http_lib.WinHttpOpenRequest(connection,license_wide('POST'),license_wide(path),nil,nil,nil,
            scheme == 'https' and 0x00800000 or 0))
        local redirect=ffi.new('unsigned long[1]',0)
        assert(license_http_lib.WinHttpSetOption(request,88,redirect,ffi.sizeof(redirect)) ~= 0, 'redirect policy failed')
        local headers=license_wide('Content-Type: application/octet-stream\r\nCache-Control: no-store\r\n')
        local buffer=ffi.new('char[?]',#body)
        ffi.copy(buffer,body,#body)
        assert(license_http_lib.WinHttpSendRequest(request,headers,0xffffffff,buffer,#body,#body,0) ~= 0, 'send failed')
        assert(license_http_lib.WinHttpReceiveResponse(request,nil) ~= 0, 'receive failed')
        local code=ffi.new('unsigned long[1]')
        local size=ffi.new('unsigned long[1]',ffi.sizeof(code))
        assert(license_http_lib.WinHttpQueryHeaders(request,0x20000013,nil,code,size,nil) ~= 0, 'status failed')
        local chunks,total={},0
        local chunk=ffi.new('char[1024]')
        local read=ffi.new('unsigned long[1]')
        while true do
            assert(license_http_lib.WinHttpReadData(request,chunk,1024,read) ~= 0, 'read failed')
            if read[0] == 0 then break end
            total=total+tonumber(read[0])
            assert(total <= 4096, 'response too large')
            chunks[#chunks+1]=ffi.string(chunk,read[0])
        end
        return table.concat(chunks),tonumber(code[0])
    end)
    for i=#handles,1,-1 do license_http_lib.WinHttpCloseHandle(handles[i]) end
    if not ok then error(response) end
    return response,status
end

function verify_license_response(context,body)
    if context.consumed then return false,{status='response_already_used',active=false} end
    context.consumed=true
    if type(body) ~= 'string' or #body > 512 then
        return false,{status='invalid_response',active=false}
    end
    local response_nonce,status,expiry,server_time,mac=body:match('^v1|([0-9a-f]+)|([a-z_]+)|(%d+)|(%d+)|([0-9a-f]+)$')
    if not response_nonce or response_nonce ~= context.nonce or #mac ~= 64 then
        return false,{status='invalid_response',active=false}
    end
    local payload=body:sub(1,#body-65)
    local expected=license_hex(license_hmac(context.secret,payload))
    if not license_equal(mac,expected) or math.abs(os.time()-tonumber(server_time)) > 120
        or os.time()-context.timestamp > 120 or os.time() < context.timestamp-5 then
        return false,{status='invalid_response',active=false}
    end
    local active=status == 'active'
    return active,{status=status,active=active,expires_at=tonumber(expiry),server_time=tonumber(server_time)}
end

function license_quote(value)
    assert(type(value) == 'string', 'string required')
    return '"'..value:gsub('[%z\1-\31\\"]', function(c)
        if c == '"' then return '\\"' end
        if c == '\\' then return '\\\\' end
        return string.format('\\u%04x',string.byte(c))
    end)..'"'
end

function prepare_license_request(key,hwid,public_key)
    assert(type(key) == 'string' and #key > 0 and #key <= 80, 'invalid key')
    if hwid == nil then hwid=get_hwid() end
    assert(type(hwid) == 'string' and #hwid > 0 and #hwid <= 128, 'invalid HWID')
    local nonce=license_hex(license_random(32))
    local secret=license_random(32)
    local timestamp=os.time()
    local message='{"key":'..license_quote(key)..',"hwid":'..license_quote(hwid)
        ..',"ts":'..timestamp..',"nonce":'..license_quote(nonce)..',"secret":'..license_quote(license_hex(secret))..'}'
    local encrypted=license_encrypt(message,public_key or default_public_key)
    local context={consumed=false,nonce=nonce,secret=secret,timestamp=timestamp}
    return encrypted,function(body)
        return verify_license_response(context,body)
    end
end

function check_license_options(options)
    local ok, pack = pcall(function()
        local body, verify = prepare_license_request(options.key, options.hwid, options.public_key)
        return { body = body, verify = verify }
    end)
    if not ok then return false,{status='client_error',active=false,message=tostring(pack)} end
    local body, verify = pack.body, pack.verify
    local sent, net = pcall(function()
        local post = options.post or license_http_post
        local response, status = post((options.url or server_url):gsub('/+$','')..'/v1/check', body, {
            ['Content-Type']='application/octet-stream',
            ['Cache-Control']='no-store'
        })
        return { response = response, status = status }
    end)
    if not sent then return false,{status='network_error',active=false,message=tostring(net)} end
    if not net or net.status ~= 200 then
        local status = net and net.status or 0
        local body = net and net.response or ''
        return false,{status='network_error',active=false,http_status=status,message='HTTP '..tostring(status)..': '..tostring(body):sub(1,256)}
    end
    return verify(net.response)
end

function check_license(key,hwid)
    return check_license_options({key=key,hwid=hwid})
end
end

local function awaitLicense(key)
    pcall(requestProfileAvatar)
    local ok, active, result = pcall(function()
        return check_license(key)
    end)
    if not ok then return false, {status='client_error', message=tostring(active)} end
    return active, result or {}
end

function LICENSE_ApplyResult(active, result)
    result = result or {}
    if LICENSE_DISABLED then
        LICENSE.active = true
        LICENSE.status = 'active'
        LICENSE.message = 'dev bypass'
        LICENSE.checking = false
        return
    end
    LICENSE.active = active and true or false
    LICENSE.status = tostring(result.status or (active and 'active' or 'inactive'))
    LICENSE.message = tostring(result.message or '')
    LICENSE.expires_at = result.expires_at
    LICENSE.checking = false
end

function LICENSE_RunCheck(key, silent, onResult)
    if LICENSE_DISABLED then
        LICENSE.active = true
        LICENSE.status = 'active'
        LICENSE.message = 'dev bypass'
        LICENSE.checking = false
        if not silent then msgChat('{32CD32}Лицензия отключена (dev)') end
        if onResult then onResult(true) end
        return
    end
    if LICENSE.checking then return end
    key = tostring(key or ''):gsub('^%s+',''):gsub('%s+$','')
    if key == '' then
        LICENSE_ApplyResult(false, {status='no_key', message='Ключ не введён'})
        if not silent then msgChat('{FF634F}Введите лицензионный ключ в настройках') end
        if onResult then onResult(false) end
        return
    end
    LICENSE.active = false
    LICENSE.checking = true
    LICENSE.status = 'checking'
    LICENSE.message = ''
    LICENSE.expires_at = nil
    Tasks.start(function()
        local ok, active, result = pcall(awaitLicense, key)
        if not ok then
            result = {status='client_error', message=tostring(active)}
            active = false
        end
        LICENSE_ApplyResult(active, result)
        if not silent then
            if LICENSE.active then
                msgChat('{32CD32}Лицензия активна')
            else
                msgChat('{FF634F}Лицензия: ' .. tostring(LICENSE.status))
            end
        end
        if onResult then onResult(LICENSE.active) end
    end)
end

local sampfuncs = require "sampfuncs"
local raknet    = require "lib.samp.raknet"

function msg(m)
    print('[NexaOilBot] ' .. tostring(m))
end
function msgChat(m)
    sampAddChatMessage('{FF634F}[{FFFFFF}NexaOilBot{FF634F}] {FFFFFF}'..tostring(m), -1)
end
function d2(x1,y1,x2,y2) return math.sqrt((x1-x2)^2+(y1-y2)^2) end
function clamp(v,a,b) return math.max(a,math.min(b,v)) end
function lerp(a,b,t) return a+(b-a)*t end
function stripColors(s) return (s or ''):gsub('{......}','') end
local windowKeys = {}
do
    ffi.cdef[[
        void* __stdcall FindWindowExA(void*, void*, const char*, const char*);
        unsigned long __stdcall GetWindowThreadProcessId(void*, unsigned long*);
        unsigned int __stdcall MapVirtualKeyA(unsigned int, unsigned int);
        int __stdcall PostMessageA(void*, unsigned int, uintptr_t, intptr_t);
    ]]
    local ui = ffi.load('user32')
    local kernel = ffi.load('kernel32')
    local owner = ffi.new('unsigned long[1]')
    local held = {}
    local function ours(hwnd)
        return hwnd ~= nil and ui.GetWindowThreadProcessId(hwnd, owner) ~= 0
            and owner[0] == kernel.GetCurrentProcessId()
    end
    local function findWindow()
        local hwnd
        repeat
            hwnd = ui.FindWindowExA(nil, hwnd, 'Grand theft auto San Andreas', nil)
            if ours(hwnd) then return hwnd end
        until hwnd == nil
    end
    local function release(key, press)
        if held[key] ~= press then return end
        held[key] = nil
        if ours(press.window) then
            ui.PostMessageA(press.window, 0x101, key, bit.bor(press.bits, 0xC0000000))
        end
    end
    function windowKeys.tap(key)
        if held[key] or sampIsChatInputActive() or sampIsDialogActive() then return false end
        local hwnd = findWindow()
        if hwnd == nil then return false end
        local press = {window=hwnd, bits=1 + ui.MapVirtualKeyA(key, 0) * 65536}
        if ui.PostMessageA(hwnd, 0x100, key, press.bits) == 0 then return false end
        held[key] = press
        wait(100)
        release(key, press)
        return true
    end
    function windowKeys.release()
        for key, press in pairs(held) do release(key, press) end
    end
end

ffi.cdef[[
    void* GetCurrentProcess();
    int ReadProcessMemory(void*, void*, void*, size_t, size_t*);
]]
local k32 = ffi.load("kernel32")
local hProc = k32.GetCurrentProcess()
local rb = ffi.new("size_t[1]")
function rpm(a, b, s)
    rb[0] = 0
    local ok = k32.ReadProcessMemory(hProc, ffi.cast("void*", a), b, s, rb)
    return ok ~= 0 and rb[0] == s
end
function ru16(a) local b=ffi.new("uint16_t[1]"); if rpm(a,b,2) then return b[0] end end
function ru32(a) local b=ffi.new("uint32_t[1]"); if rpm(a,b,4) then return b[0] end end
function rf(a)
    local b=ffi.new("float[1]")
    if rpm(a,b,4) then
        local v=b[0]
        if v==v and v~=math.huge and v~=-math.huge then return v end
    end
end



function mkPlayerSync(copyFrom)
    if copyFrom == nil then copyFrom = true end
    local dt = 'struct PlayerSyncData'
    local data = ffi.new(dt, {})
    local raw  = tonumber(ffi.cast('uintptr_t', ffi.new(dt .. '*', data)))
    if copyFrom then
        local _, pid = sampGetPlayerIdByCharHandle(PLAYER_PED)
        pcall(sampStorePlayerOnfootData, pid, raw)
    end
    local function send()
        local bs = raknetNewBitStream()
        raknetBitStreamWriteInt8(bs, raknet.PACKET.PLAYER_SYNC)
        raknetBitStreamWriteBuffer(bs, raw, ffi.sizeof(data))
        raknetSendBitStreamEx(bs, sampfuncs.HIGH_PRIORITY,
                              sampfuncs.UNRELIABLE_SEQUENCED, 1)
        raknetDeleteBitStream(bs)
    end
    return setmetatable({send = send}, {
        __index    = function(_, k) return data[k] end,
        __newindex = function(_, k, v) data[k] = v end,
    })
end




function getClosestPickup(models, refX, refY, refZ, maxDist, excludeId)
    if type(sampGetPickupPoolPtr) ~= "function" then return nil end
    local okPool, pPu = pcall(sampGetPickupPoolPtr)
    if not okPool or not pPu or pPu == 0 then return nil end
    local closest = nil
    local minDist = maxDist or 9999.0
    for i = 0, 4095 do
        local okId, id = pcall(readMemory, pPu + 16388 + 4 * i, 4)
        if okId and id and id ~= -1 and i ~= excludeId then
            local okModel, model = pcall(readMemory, (i * 20) + 61444 + pPu, 4, false)
            if okModel and model then
                local match = false
                for _, m in ipairs(models) do
                    if model == m then match = true; break end
                end
                if match then
                    local okH, handle = pcall(sampGetPickupHandleBySampId, i)
                    if okH and handle and doesPickupExist(handle) then
                        local okC, tx, ty, tz = pcall(getPickupCoordinates, handle)
                        if okC and tx then
                            local dist = getDistanceBetweenCoords3d(refX, refY, refZ, tx, ty, tz)
                            if dist < minDist then
                                minDist = dist
                                closest = {id = i, handle = handle, x = tx, y = ty, z = tz, model = model}
                            end
                        end
                    end
                end
            end
        end
    end
    return closest
end

function waitClosestPickup(models, refX, refY, refZ, maxDist, timeoutMs, excludeId)
    timeoutMs = timeoutMs or 8000
    local t0 = os.clock()
    local found = nil
    while os.clock() - t0 < (timeoutMs / 1000) do
        found = getClosestPickup(models, refX, refY, refZ, maxDist, excludeId)
        if found then return found end
        wait(200)
    end
    return found
end



function findPickupQuick(models, refX, refY, refZ, maxDist, excludeId)
    local found = getClosestPickup(models, refX, refY, refZ, maxDist, excludeId)
    if found then return found end
    local t0 = os.clock()
    while os.clock() - t0 < 1.2 do
        wait(50)
        found = getClosestPickup(models, refX, refY, refZ, maxDist, excludeId)
        if found then return found end
    end
    return nil
end


local OWN = {car = nil, expectedVehicleExit = false, vehicleExitEventAt = 0}
local ADDR_MODEL_INFO = 0xA9B0C8
local COL_MODEL_OFFSETS = {0x0C, 0x14, 0x10, 0x18}
local BBOX_CACHE = {}

function tryReadBBox(cm)
    if not cm or cm < 0x10000 then return nil end
    local x1,y1,z1 = rf(cm+0x00), rf(cm+0x04), rf(cm+0x08)
    local x2,y2,z2 = rf(cm+0x0C), rf(cm+0x10), rf(cm+0x14)
    if not (x1 and y1 and z1 and x2 and y2 and z2) then return nil end
    local dx,dy,dz = x2-x1, y2-y1, z2-z1
    if dx <= 0.3 or dx >= 30 or dy <= 0.3 or dy >= 30 or dz <= 0.1 or dz >= 30 then return nil end
    return {x=x1,y=y1,z=z1}, {x=x2,y=y2,z=z2}
end

function getBBoxFromModel(model_id)
    if not model_id or model_id <= 0 then return nil end
    local mi = ru32(ADDR_MODEL_INFO + model_id * 4)
    if not mi or mi < 0x10000 then return nil end
    for _, off in ipairs(COL_MODEL_OFFSETS) do
        local cm = ru32(mi + off)
        if cm and cm >= 0x10000 then
            local minV, maxV = tryReadBBox(cm)
            if minV and maxV then return minV, maxV end
        end
    end
    return nil
end

function getVehicleSize(carHandle)
    if not carHandle or type(getCarPointer) ~= "function" then return nil end
    local okp, ptr = pcall(getCarPointer, carHandle)
    if not okp or not ptr or ptr < 0x10000 then return nil end
    local mid = ru16(ptr + 0x22)
    if not mid or mid <= 0 then return nil end
    if BBOX_CACHE[mid] then return BBOX_CACHE[mid] end
    local minV, maxV = getBBoxFromModel(mid)
    if not minV then return nil end
    local halfW = math.max(math.abs(minV.x), math.abs(maxV.x))
    local halfL = math.max(math.abs(minV.y), math.abs(maxV.y))
    local res = {halfW = halfW, halfL = halfL, model = mid}
    BBOX_CACHE[mid] = res
    return res
end

local WATER_RIGS = {
    {bizNumber=242, x=824.0286,   y=559.9875,   z=15.7269, buyPickup={x=830.8013,   y=564.1176,   z=14.0178}},
    {bizNumber=243, x=-714.8657,  y=1867.1082,  z=15.9306, buyPickup={x=-717.8364,  y=1873.9644,  z=14.1334}},
    {bizNumber=244, x=-3183.5479, y=-370.8011,  z=16.9163, buyPickup={x=-3190.2742, y=-366.9694,  z=14.9888}},
    {bizNumber=245, x=345.2241,   y=360.6177,   z=16.2000, buyPickup={x=351.5299,   y=365.3330,   z=14.4752}},
    {bizNumber=247, x=197.7544,   y=3293.9607,  z=16.7148, buyPickup={x=190.7579,   y=3291.4822,  z=14.5910}},
    {bizNumber=248, x=-1070.2727, y=-3184.9438, z=16.2602, buyPickup={x=-1066.8680, y=-3191.7629, z=14.5520}},
}

local GROUND_RIGS = WATER_RIGS
local WATER_BIZ = { [242]=true, [243]=true, [244]=true, [245]=true, [247]=true, [248]=true }

function nearRigFoundation(px, py, pz, rig)
    rig = rig or CYCLE.rig
    local f = rig and rig.foundation
    if not f then return false end
    local hx = (f.sx or 10) * 0.5 + 1.8
    local hy = (f.sy or 14) * 0.5 + 1.8
    local dx, dy = math.abs(px - f.x), math.abs(py - f.y)
    local inside = (dx <= hx and dy <= hy) or (dx <= hy and dy <= hx)
    if not inside then return false end
    local deckZ = f.z + 0.35
    return pz < deckZ + 0.15
end

function needsPlatformJump(px, py, pz, tx, ty, tz)
    return false
end



local ti = nil
do
    local path = getWorkingDirectory() .. '/resource/NexaOilBot/tabler_icons.lua'
    local ok, mod = pcall(dofile, path)
    if not ok or type(mod) ~= 'table' then
        ok, mod = pcall(require, 'tabler_icons')
    end
    if ok and type(mod) == 'table' then
        ti = mod
    else
        print('[NexaOilBot] tabler_icons не найден: ' .. tostring(mod))
    end
end

local TI = { ready = false }
local TI_CFG, TI_RANGES

function TI.glyph(name)
    if not TI.ready or not ti or not name then return '' end
    local ok, g = pcall(function() return ti(name) end)
    if ok and type(g) == 'string' then return g end
    return ''
end

function TI.initFont()
    TI.ready = false
    if not ti then return end
    local ok, err = pcall(function()
        TI_CFG = imgui.ImFontConfig()
        TI_CFG.MergeMode = true
        TI_CFG.PixelSnapH = true
        TI_RANGES = imgui.new.ImWchar[3](ti.min_range, ti.max_range, 0)
        local data = ti.get_font_data_base85()
        assert(data, 'tabler get_font_data_base85 nil')
        local font = imgui.GetIO().Fonts:AddFontFromMemoryCompressedBase85TTF(data, 14.0, TI_CFG, TI_RANGES)
        TI.ready = font ~= nil and font ~= ffi.NULL
    end)
    if not ok then
        print('[NexaOilBot] tabler font: ' .. tostring(err))
    end
end

function TI.fetchAll() end
function TI.fileOk() return TI.ready end
function TI.loadNames() return 0 end

local RIG_ROUTES = {}
local PIER_ROUTE = nil

function routeDir()
    return getWorkingDirectory() .. "\\resource\\NexaOilBot\\route\\"
end

local ROUTE_KEY = "NexaOil#r0ute-k3y"

function routeKeySeed(key)
    local s = 0x9E3779B9
    for i = 1, #key do
        s = bit.bxor(bit.rol(s, 5), key:byte(i))
    end
    return bit.tobit(s)
end

function decodeRouteData(data)
    if #data < 16 or data:sub(1, 4) ~= "NXR1" then return nil end
    local b1, b2, b3, b4 = data:byte(5, 8)
    local nonce = bit.tobit(b1 + b2 * 256 + b3 * 65536 + b4 * 16777216)
    local n = #data - 8
    local x = bit.bxor(routeKeySeed(ROUTE_KEY), nonce)
    if x == 0 then x = 0x6D2B79F5 end
    local buf = ffi.new("uint8_t[?]", n)
    local c = 0x1F3D5B79
    for i = 0, n - 1 do
        x = bit.bxor(x, bit.lshift(x, 13))
        x = bit.bxor(x, bit.rshift(x, 17))
        x = bit.bxor(x, bit.lshift(x, 5))
        local v = bit.bxor(data:byte(9 + i), bit.band(bit.rshift(x, 24), 0xFF))
        buf[i] = v
    end
    for i = 0, n - 5 do
        c = bit.bxor(bit.rol(c, 3), buf[i])
    end
    local stored = bit.tobit(buf[n - 4] + buf[n - 3] * 256 + buf[n - 2] * 65536 + buf[n - 1] * 16777216)
    if bit.tobit(c) ~= stored then return nil end
    local cnt = buf[0] + buf[1] * 256 + buf[2] * 65536 + buf[3] * 16777216
    if cnt < 2 or 4 + cnt * 12 + 4 ~= n then return nil end
    local fl = ffi.cast("float*", buf + 4)
    local pts = {}
    for i = 0, cnt - 1 do
        local x, y, z = fl[i * 3], fl[i * 3 + 1], fl[i * 3 + 2]
        if not (finiteNumber(x) and finiteNumber(y) and finiteNumber(z)) then return nil end
        pts[#pts + 1] = {x = x, y = y, z = z}
    end
    return pts
end

function parseRouteFile(path)
    local f = io.open(path, "rb")
    if not f then return nil end
    local data = f:read("*a")
    f:close()
    if not data then return nil end
    if data:sub(1, 4) == 'NXR1' then
        return decodeRouteData(data)
    end
    local frames = {}
    local station = 0
    for line in data:gmatch("[^\r\n]+") do
        if line:match("^%s*Vehicle%[") then
            local x, y, z, sx, sy, sz, qw, qx, qy, qz, keys, lr, ud, lean, timer
            local body = line:match("Vehicle%[(.-)%]%s*$")
            if body then
                local nums = {}
                for n in body:gmatch("([-%d%.]+)") do nums[#nums+1] = tonumber(n) end
                if #nums >= 15 then
                    x,y,z = nums[1],nums[2],nums[3]
                    sx,sy,sz = nums[4],nums[5],nums[6]
                    qw,qx,qy,qz = nums[7],nums[8],nums[9],nums[10]
                    keys,lr,ud,lean,timer = nums[11],nums[12],nums[13],nums[14],nums[15]
                elseif #nums >= 3 then
                    x,y,z = nums[1],nums[2],nums[3]
                    sx,sy,sz,qw,qx,qy,qz = 0,0,0,1,0,0,0
                    keys,lr,ud,lean,timer = 0,0,0,0,20
                end
            end
            x, y, z = tonumber(x), tonumber(y), tonumber(z)
            if finiteNumber(x) and finiteNumber(y) and finiteNumber(z) then
                sx, sy, sz = tonumber(sx) or 0, tonumber(sy) or 0, tonumber(sz) or 0
                qw = tonumber(qw) or 1
                qx, qy, qz = tonumber(qx) or 0, tonumber(qy) or 0, tonumber(qz) or 0
                keys = math.floor(tonumber(keys) or 0)
                lr = math.floor(tonumber(lr) or 0)
                ud = math.floor(tonumber(ud) or 0)
                lean = tonumber(lean) or 0
                timer = math.floor(tonumber(timer) or 20)
                if timer < 0 then timer = 0 end
                if timer > 500 then timer = 500 end
                if #frames > 0 then
                    local p = frames[#frames]
                    station = station + math.sqrt((x-p.x)^2+(y-p.y)^2+(z-p.z)^2)
                end
                frames[#frames + 1] = {
                    x=x, y=y, z=z, sx=sx, sy=sy, sz=sz,
                    qw=qw, qx=qx, qy=qy, qz=qz,
                    keys=keys, lr=lr, ud=ud, lean=lean,
                    timer=timer, station=station,
                }
            end
        end
    end
    if #frames < 2 then return nil end
    return frames
end

function loadAllRoutes()
    RIG_ROUTES = {}
    PIER_ROUTE = nil
    local dir = routeDir()
    local loaded, missing = 0, {}
    for _, rig in ipairs(WATER_RIGS) do
        local id = rig.bizNumber
        local p = dir .. string.format("%d.route", id)
        if doesFileExist(p) then
            local pts = parseRouteFile(p)
            if pts and #pts >= 2 then
                RIG_ROUTES[id] = pts
                loaded = loaded + 1
                if not PIER_ROUTE then
                    local s = pts[1]
                    PIER_COORDS = { x = s.x, y = s.y, z = s.z or 0 }
                end
            else
                missing[#missing + 1] = id
            end
        else
            missing[#missing + 1] = id
        end
    end
    if loaded > 0 then
        msg(string.format('Водные маршруты: %d/%d (пирс %.1f, %.1f, %.1f)',
            loaded, #WATER_RIGS, PIER_COORDS.x, PIER_COORDS.y, PIER_COORDS.z or 0))
    else
        msg('{FF634F}Маршруты водных вышек не найдены (нужны 242.route ... в resource/NexaOilBot/route/)')
    end
    if #missing > 0 then
        msg('{FFD700}Нет файлов: ' .. table.concat(missing, ", "))
    end
    return loaded
end

function reverseRoute(route)
    if not route then return nil end
    local r = {}
    for i = #route, 1, -1 do r[#r + 1] = route[i] end
    return r
end

function nearestRouteIndex(route, x, y)
    local bestI, bestD = 1, 1e12
    for i = 1, #route do
        local d = d2(x, y, route[i].x, route[i].y)
        if d < bestD then bestD, bestI = d, i end
    end
    return bestI, bestD
end

local LOAD_PICKUPS = {}
local PIER_LOAD_PICKUP = nil
local PIER_LANDING = {x=-2077.8589, y=1419.2172, z=23.7032}
local PIER_SELL = {x=-2069.1274, y=1421.9183, z=22.4281}
local PIER_COORDS = {x=PIER_LANDING.x, y=PIER_LANDING.y, z=PIER_LANDING.z}

local CHEST_IMG_BASE = "https://raw.githubusercontent.com/ScriptRoblox-ay9/NexaProject/main/moonloader/"
local CHEST_IMG_URLS = {
    [3623]="3623.png",[4792]="4792.png",[3992]="3992.png",[7350]="7350.png",
    [4242]="4242.png",[4793]="4793.png",[4794]="4794.png",[3920]="3920.png",
    [1852]="1852.png",[1766]="1766.png",[1767]="1767.png",[1768]="1768.png",[1769]="1769.png",
    [5323]="5323.png",[5479]="5479.png",[2187]="2187.png",[2149]="2149.png",
    [3565]="3565.png",[1853]="1853.png",[7480]="7480.png",
    [1637]="1637.png",[1638]="1638.png",[1639]="1639.png",[1770]="1770.png",
    [1939]="1939.png",[2002]="2002.png",[3559]="3559.png",[3991]="3991.png",
    [4584]="4584.png",[6199]="6199.png",[6234]="6234.png",[7418]="7418.png",
    [7759]="7759.png",[8095]="8095.png",[8096]="8096.png",[8552]="8552.png",
    [8949]="8949.png",[8965]="8965.png",[9538]="9538.png",[9764]="9764.png",
}

local allCases = {
    [3623]="Ларец дальнобойщика",[4792]="Ларец пилота",[3992]="Ларец Водителя Автобуса",
    [7350]="Ларец инкассатора",[4242]="Ларец рыболова",[4793]="Ларец развозчика",
    [4794]="Ларец кладоискателя",[3920]="Concept Car Luxury",[1852]="Super Car Box",
    [1766]="Ящик Marvel",[1767]="Ящик Джентльменов",[1768]="Ящик Minecraft",[1769]="Супер мото-ящик",
    [5323]="Ларец Vice City",[5479]="Ларец Tidex",[2187]="Ларец аксессуаров",
    [2149]="Ларец Олигарха",[3565]="Ларец крафтера",[1853]="Ларец с премией",
    [7480]="Ларец Fortnite",
    [1637]="Rare Box Yellow",[1638]="Rare Box Red",[1639]="Rare Box Blue",
    [1770]="Супер авто-ящик",[1939]="Ностальгический ящик",[2002]="Одежда из секонд-хенда",
    [3559]="Ларец организации",[3991]="Ларец Mortal Combat",[4584]="Рандомный Ларец",
    [6199]="Ларец семейных охранников",[6234]="Ларец петуха",[7418]="ящик рыболова",
    [7759]="Ларец Arizona",[8095]="Голубой Ларец Миража",[8096]="Золотой Ларец Миража",
    [8552]="Ларец мусорщика",[8949]="рулетка тьмы",[8965]="рулетка гетто",
    [9538]="Кейс Глента",[9764]="Кейс Нового Сезона",
}

local CHEST_DIR = getWorkingDirectory() .. "\\resource\\NexaOilBot\\chest\\"
local CHEST_TEX = {}
local CHEST_TEX_TRIED = {}
local CHEST_DL = {
    queue = {}, active = false, current_id = nil, current_dl_id = nil,
    completed = 0, total = 0, failed = 0, last_percent = 0, current_filename = "",
}

function ensureChestDir()
    if not doesDirectoryExist(getWorkingDirectory().."\\resource") then createDirectory(getWorkingDirectory().."\\resource") end
    if not doesDirectoryExist(getWorkingDirectory().."\\resource\\NexaOilBot") then createDirectory(getWorkingDirectory().."\\resource\\NexaOilBot") end
    if not doesDirectoryExist(CHEST_DIR) then createDirectory(CHEST_DIR) end
end

function chestFileOk(path)
    if not doesFileExist(path) then return false end
    local f = io.open(path, "rb")
    if not f then return false end
    local sz = f:seek("end")
    f:close()
    return sz and sz > 200
end

local CHEST_ST = {
    DOWNLOADING = (dlstatus and dlstatus.STATUS_DOWNLOADINGDATA) or 5,
    DONE = (dlstatus and dlstatus.STATUSEX_ENDDOWNLOAD) or 58,
}

function chestFinishDownload(ok)
    local id = CHEST_DL.current_id
    CHEST_DL.active = false
    CHEST_DL.startedAt = nil
    CHEST_DL.current_id = nil
    CHEST_DL.last_percent = 0
    if ok then
        CHEST_DL.completed = (CHEST_DL.completed or 0) + 1
        if id then CHEST_TEX[id], CHEST_TEX_TRIED[id] = nil, nil end
    else
        CHEST_DL.completed = (CHEST_DL.completed or 0) + 1
        CHEST_DL.failed = (CHEST_DL.failed or 0) + 1
    end
end

local function chestIsImage(path)
    local f = io.open(path, "rb")
    if not f then return false end
    local head = f:read(4) or ""
    local size = f:seek("end")
    f:close()
    return size and size > 200 and (head:sub(2, 4) == "PNG" or head:sub(1, 2) == "\255\216")
end

function chestCommitDownload(tmp, fpath)
    local ok = chestIsImage(tmp)
    if ok then
        os.remove(fpath)
        ok = os.rename(tmp, fpath) and true or false
    end
    if not ok then os.remove(tmp) end
    return ok or chestFileOk(fpath)
end

function chestBuildQueue(force)
    ensureChestDir()
    CHEST_DL.queue = {}
    CHEST_DL.completed = 0
    CHEST_DL.failed = 0
    CHEST_DL.total = 0
    CHEST_DL.active = false
    CHEST_DL.current_id = nil
    CHEST_DL.startedAt = nil
    local ids = {}
    for id, _ in pairs(CHEST_IMG_URLS) do
        if type(id) == 'number' then ids[#ids + 1] = id end
    end
    table.sort(ids)
    for _, id in ipairs(ids) do
        CHEST_DL.total = CHEST_DL.total + 1
        local fpath = CHEST_DIR .. (CHEST_IMG_URLS[id] or (tostring(id) .. '.png'))
        if force then
            CHEST_DL.queue[#CHEST_DL.queue + 1] = id
        else
            if chestFileOk(fpath) then
                CHEST_DL.completed = CHEST_DL.completed + 1
            else
                CHEST_DL.queue[#CHEST_DL.queue + 1] = id
            end
        end
    end
    if #CHEST_DL.queue > 0 then
        msg(string.format('Загрузка картинок: %d из %d', #CHEST_DL.queue, CHEST_DL.total))
    elseif CHEST_DL.total > 0 then
        msg(string.format('Все картинки на месте (%d)', CHEST_DL.total))
    end
end

function chestDownloadTick()
    if CHEST_DL.active then
        local t0 = CHEST_DL.startedAt or os.clock()
        if os.clock() - t0 > 20 then
            print('[NexaOilBot] chest download timeout id=' .. tostring(CHEST_DL.current_id))
            chestFinishDownload(chestFileOk(CHEST_DIR .. CHEST_DL.current_filename))
        else
            return
        end
    end
    while #CHEST_DL.queue > 0 do
        local chest_id = CHEST_DL.queue[1]
        local fname = CHEST_IMG_URLS[chest_id] or (tostring(chest_id) .. '.png')
        local fpath = CHEST_DIR .. fname
        if chestFileOk(fpath) then
            table.remove(CHEST_DL.queue, 1)
            CHEST_DL.completed = (CHEST_DL.completed or 0) + 1
        else
            break
        end
    end
    if #CHEST_DL.queue == 0 then return end

    local chest_id = table.remove(CHEST_DL.queue, 1)
    local fname = CHEST_IMG_URLS[chest_id] or (tostring(chest_id) .. '.png')
    local fpath = CHEST_DIR .. fname
    local url = CHEST_IMG_BASE .. fname
    ensureChestDir()
    CHEST_DL.active = true
    CHEST_DL.current_id = chest_id
    CHEST_DL.current_filename = fname
    CHEST_DL.last_percent = 0
    CHEST_DL.startedAt = os.clock()
    local tmp = fpath .. ".tmp"
    os.remove(tmp)
    local token = {}
    CHEST_DL.token = token
    local ok = pcall(downloadUrlToFile, url, tmp, function(_, status, p1, p2)
        if CHEST_DL.token ~= token then return end
        if status == CHEST_ST.DOWNLOADING then
            if tonumber(p2) and tonumber(p2) > 0 then
                CHEST_DL.last_percent = math.floor((tonumber(p1) or 0) / tonumber(p2) * 100)
            end
        elseif status == CHEST_ST.DONE then
            CHEST_DL.token = nil
            chestFinishDownload(chestCommitDownload(tmp, fpath))
        end
    end)
    if not ok then chestFinishDownload(chestFileOk(fpath)) end
end

function getChestTexture(id)
    id = tonumber(id)
    if not id then return nil end
    if CHEST_TEX[id] then return CHEST_TEX[id] end
    local now = os.time()
    if CHEST_TEX_TRIED[id] and now < CHEST_TEX_TRIED[id] then return nil end
    CHEST_TEX_TRIED[id] = now + 3
    local fname = CHEST_IMG_URLS[id] or (tostring(id) .. '.png')
    local fpath = CHEST_DIR .. fname
    local pathAlt = CHEST_DIR .. tostring(id) .. '.png'
    local usePath = nil
    if doesFileExist(fpath) and chestFileOk(fpath) then usePath = fpath
    elseif doesFileExist(pathAlt) and chestFileOk(pathAlt) then usePath = pathAlt end
    if not usePath then return nil end
    local ok, tex = pcall(function()
        return imgui.CreateTextureFromFile and imgui.CreateTextureFromFile(usePath) or nil
    end)
    if ok and tex and tex ~= false and tex ~= 0 then
        CHEST_TEX_TRIED[id] = nil
        CHEST_TEX[id] = tex
        return tex
    end
    return nil
end

local OBSTACLE_SIDE_CLEAR  = 3.0
local OBSTACLE_COORDS = {}

function getObjCoords(obj)
    if not obj or not doesObjectExist(obj) then return nil end
    local a, b, c, d = getObjectCoordinates(obj)
    if type(a) == "boolean" then
        if a and type(b) == "number" then return b, c, d end
        return nil
    end
    if type(a) == "number" then return a, b, c end
    return nil
end

MODEL_BOX_CACHE = {}

function finiteNumber(v)
    return type(v) == 'number' and v == v and v ~= math.huge and v ~= -math.huge
end

local function boxFromMinMax(minX, minY, maxX, maxY)
    if not (finiteNumber(minX) and finiteNumber(minY)
        and finiteNumber(maxX) and finiteNumber(maxY)) then
        return nil
    end
    local width = math.abs(maxX - minX)
    local length = math.abs(maxY - minY)
    if width < 0.2 or length < 0.2 or width > 40 or length > 60 then
        return nil
    end
    return {
        halfW = width * 0.5,
        halfL = length * 0.5,
        offX = (minX + maxX) * 0.5,
        offY = (minY + maxY) * 0.5,
    }
end

function getModelBox2D(model)
    model = tonumber(model)
    if not model then return nil end
    local cached = MODEL_BOX_CACHE[model]
    if cached ~= nil then return cached or nil end

    local box = nil
    if type(getBBoxFromModel) == 'function' then
        local minV, maxV = getBBoxFromModel(model)
        if minV and maxV then
            box = boxFromMinMax(minV.x, minV.y, maxV.x, maxV.y)
        end
    end
    if not box and type(getModelDimensions) == 'function' then
        local a, b, c, d, e, f = getModelDimensions(model)
        local minX, minY, maxX, maxY
        if type(a) == 'boolean' then
            if a then minX, minY, maxX, maxY = b, c, e, f end
        else
            minX, minY, maxX, maxY = a, b, d, e
        end
        box = boxFromMinMax(minX, minY, maxX, maxY)
    end

    MODEL_BOX_CACHE[model] = box or false
    return box
end

function makeOBB(x, y, heading, halfW, halfL)
    local h = math.rad(heading or 0)
    return {
        x = x, y = y,
        rx = math.cos(h), ry = math.sin(h),
        fx = -math.sin(h), fy = math.cos(h),
        halfW = halfW, halfL = halfL,
    }
end

function obbIntersects(a, b, margin)
    margin = margin or 0
    local axes = {
        {a.rx, a.ry}, {a.fx, a.fy},
        {b.rx, b.ry}, {b.fx, b.fy},
    }
    local dx, dy = b.x - a.x, b.y - a.y
    for _, axis in ipairs(axes) do
        local ax, ay = axis[1], axis[2]
        local dist = math.abs(dx * ax + dy * ay)
        local ra = a.halfW * math.abs(a.rx * ax + a.ry * ay)
                 + a.halfL * math.abs(a.fx * ax + a.fy * ay)
        local rb = b.halfW * math.abs(b.rx * ax + b.ry * ay)
                 + b.halfL * math.abs(b.fx * ax + b.fy * ay)
        if dist > ra + rb + margin then
            return false
        end
    end
    return true
end

function getObjectHeadingSafe(obj)
    if type(getObjectHeading) ~= 'function' or not obj then return 0 end
    if not doesObjectExist(obj) then return 0 end
    local h = getObjectHeading(obj)
    if finiteNumber(h) then return h end
    return 0
end

local GPS = {
    pending = false,
    pendingRigs = false,
    phase = 'ground',
    chainWater = false,
    last = 0,
    cooldown = 15,
    sortByOil = true,
    waterDelayMs = 10000,
}

function GPS.digits(v) return tonumber((tostring(v or ''):gsub('[^%d]', ''))) end

function parseCashAmount(s)
    if not s or s == '' then return nil end
    local raw = s:match(':[Cc][Aa][Ss][Hh]:%s*([%d%.,%s]+)')
        or s:match('[Cc][Aa][Ss][Hh]%s*:?%s*([%d%.,%s]+)')
        or s:match('получили%s+:?[Cc]?[Aa]?[Ss]?[Hh]?:?%s*([%d%.,%s]+)')
        or s:match('за%s+([%d%.,%s]+)%s*[%?%.]?')
        or s:match('%$%s*([%d%.,%s]+)')
    if not raw then
        raw = s:match('([%d]+[%d%.,%s]*%d)')
    end
    if not raw then return nil end
    return tonumber((raw:gsub('[^%d]', '')))
end

function requestGPS(force, phase, chain)
    phase = 'water'
    local now = os.clock()
    if not force and (now - GPS.last) < GPS.cooldown then return end
    if not isSampAvailable() then return end
    if sampIsDialogActive() then
        Tasks.start(function()
            wait(3000)
            requestGPS(true, phase, chain)
        end)
        return
    end
    GPS.last = now
    GPS.phase = 'water'
    GPS.chainWater = false
    GPS.pending = true
    GPS.pendingRigs = false
    sampSendChat('/gps')
    print('[NexaOilBot] GPS request phase=water')
end

function GPS.parseLine(clean)
    if not clean or clean == '' then return end
    clean = clean:gsub('НОМЕР БИЗНЕСА', 'Номер бизнеса'):gsub('ЛИТРОВ', 'литров')
    if clean:find('Бизнес', 1, true) and clean:find('Запас', 1, true) then return end
    if clean:find('Владелец', 1, true) and not clean:find('Номер бизнеса', 1, true) then return end

    local idx = tonumber(clean:match("^%s*(%d+)%."))
    local biz = tonumber(clean:match("Номер бизнеса%s*:?%s*(%d+)"))
    if not biz then return end

    local liters, max
    do
        local cols = {}
        for col in (clean .. '\t'):gmatch('([^\t]*)\t') do
            cols[#cols + 1] = col
        end
        if #cols >= 2 then
            for _, col in ipairs(cols) do
                local a, b = col:match("([%d%.,]+)%s*/%s*([%d%.,]+)")
                if a and b and col:lower():find('литр', 1, true) then
                    liters, max = GPS.digits(a), GPS.digits(b)
                    break
                end
            end
            if not (liters and max) then
                for _, col in ipairs(cols) do
                    local a, b = col:match("^%s*([%d%.,]+)%s*/%s*([%d%.,]+)%s*$")
                    if a and b then
                        liters, max = GPS.digits(a), GPS.digits(b)
                        break
                    end
                end
            end
        end
    end

    clean = clean:gsub('\t', ' ')

    if not (liters and max) then
        local a, b = clean:match("([%d%.,]+)%s*/%s*([%d%.,]+)%s*литров")
        if a and b then
            liters, max = GPS.digits(a), GPS.digits(b)
        end
    end
    if not (liters and max) then
        local after = clean:match("Номер бизнеса%s*:?%s*%d+%s*(.+)$") or ''
        after = after:match("^(.-)%s+1%s+литр") or after
        local a, b = after:match("([%d%.,]+)%s*/%s*([%d%.,]+)")
        if a and b then
            liters, max = GPS.digits(a), GPS.digits(b)
        end
    end
    if not (liters and max and max > 0) then return end
    if liters > max * 2 then
        local s = tostring(liters)
        local bs = tostring(biz)
        if s:sub(1, #bs) == bs then
            local rest = tonumber(s:sub(#bs + 1))
            if rest and rest <= max * 2 then liters = rest end
        end
    end
    if liters > max then liters = max end
    if liters < 0 then liters = 0 end
    if liters > 1000000 then return end

    local owner = clean:match("литров%s+(.+)$") or ''
    owner = owner:gsub('^%s+', ''):gsub('%s+$', '')
    owner = owner:gsub('^1%s+литр[^%s]*%s*', '')
    owner = owner:gsub('^:CASH:[^%s]*%s*', '')
    owner = owner:gsub('^[%d%.,]+%s*', '')
    return idx, biz, liters, max, owner
end

function GPS.applyLine(clean)
    local idx, biz, liters, max, owner = GPS.parseLine(clean)
    if not (biz and liters and max) then return nil end
    local target = nil
    for _, rig in ipairs(WATER_RIGS) do
        if rig.bizNumber == biz then target = rig; break end
    end
    if target then
        target.liters = liters
        target.max = max
        target.owner = owner
        return 'water'
    end
end

local ENC = { key = 'oilbot_secret' }

function ENC.read(path)
    local f = io.open(path, 'rb')
    if not f then return nil end
    local raw = f:read('*a') or ''
    f:close()
    local n = #raw
    if n == 0 then return nil end
    if n > 8 * 1024 * 1024 then
        print('[NexaOilBot] ENC file too large: ' .. tostring(n))
        return nil
    end
    local key, kl = ENC.key, #ENC.key
    local out = ffi.new('uint8_t[?]', n)
    for i = 0, n - 1 do
        out[i] = bit.bxor(raw:byte(i + 1), key:byte((i % kl) + 1))
    end
    local ok, t = pcall(decodeJson, ffi.string(out, n))
    if ok and type(t) == 'table' then return t end
    return nil
end

function ENC.thin(pts)
    if #pts < 2 then return nil end
    local out = { pts[1] }
    for i = 2, #pts - 1 do
        local a, b = out[#out], pts[i]
        if d2(a.x, a.y, b.x, b.y) >= 3.5 then out[#out + 1] = b end
    end
    out[#out + 1] = pts[#pts]
    return out
end

function ENC.load()
    local dir = routeDir()
    local function ingest(name)
        local ok, data = pcall(ENC.read, dir .. name)
        if not ok then
            print('[NexaOilBot] ENC ' .. name .. ': ' .. tostring(data))
            return 0
        end
        if type(data) ~= 'table' then return 0 end
        local n = 0
        for key, pts in pairs(data) do
            if type(pts) == 'table' then
                local keyStr = tostring(key)
                local id = tonumber(keyStr:match('(%d+)'))
                local r = ENC.thin(pts)
                if id and r and #r >= 2 and not (id >= 242 and id <= 250) then
                    RIG_ROUTES[keyStr] = r
                    n = n + 1
                end
            end
        end
        return n
    end
    local g = ingest('ground.enc')
    print(string.format('[NexaOilBot] ENC loaded: ground.enc=%d (water routes via .route files)', g))
end

local SCRIPT_DIR = (thisScript().path or ''):match('^(.*[/\\])') or (getWorkingDirectory() .. '\\')
local CFG_DIR  = SCRIPT_DIR .. 'config\\NexaOilBot\\'
local INI_PATH = CFG_DIR .. 'NexaOilBot.ini'
local JSON_PATH = CFG_DIR .. 'NexaOilBot.json'

do
    local base = SCRIPT_DIR .. 'config'
    if not doesDirectoryExist(base) then createDirectory(base) end
    if not doesDirectoryExist(CFG_DIR) then createDirectory(CFG_DIR) end
end

local function toBool(v, default)
    if v == nil then return default end
    if type(v) == 'boolean' then return v end
    if type(v) == 'number' then return v ~= 0 end
    v = tostring(v):lower()
    if v == 'true' or v == '1' or v == 'yes' then return true end
    if v == 'false' or v == '0' or v == 'no' then return false end
    return default
end

local ini
local blockedConfig = {}
local function protectConfig(path)
    local name = path .. '.invalid.' .. os.time()
    local index = 0
    while doesFileExist(name .. '.' .. index) do index = index + 1 end
    local f = io.open(path, 'rb')
    local raw = f and f:read('*a')
    if f then f:close() end
    local backup = raw and io.open(name .. '.' .. index, 'wb')
    local copied = backup and backup:write(raw)
    local closed = backup and backup:close()
    if copied and closed then
        print('[NexaOilBot] Invalid config backed up: ' .. name .. '.' .. index)
    else
        blockedConfig[path] = true
        print('[NexaOilBot] Config unavailable; saving suspended: ' .. path)
    end
end

do
local defaults = {
    set = {
        posX=500, posY=500, stats=false,
        allaz=0, allmon=0, azSpentAll=0, azGainedAll=0, bonusSum=0, barellcost=40000,
        moneySpentAll=0, waterMoneySpentAll=0, groundMoneySpentAll=0,
        waterAllmon=0, groundAllmon=0,
        minifpsup=false, zaronwin=false, azonwin=false, stamponwin=false,
        today=0, zartoday=0, zaraztoday=0, stampToday=0, stampAll=0,
        log=false, azbarcost=12, autotake=false, autoput=false,
        cd=60, currentVersion=-1, skipOilDialog=false, minMsgChat=false,
        fastEnter=false, apSmartLane=true, apLaneOffset=0.8, sortByOil=true,
        apDrawRoute=false,
        
        
        showHUD=true, hotkeyEnabled=true, hotkeyCode=0x58,
        uiTheme=0,
        uiScale=2,
        uiSounds=true, uiSoundVol=60,
        licenseKey='',
        lastRig=0,
        lastState="",
        glassEnabled=true, glassAlpha=0.88, glassDepth=14, glassBlurPixels=4, glassIterations=2,
        glassRadius=11, glassEdgeAlpha=0.16, glassFadeSteps=6, glassCardAlpha=0.62,
        glassTintR=0.58, glassTintG=0.66, glassTintB=0.86, glassTintA=0.28,
    },
}

local ok, loaded = pcall(inicfg.load, {}, INI_PATH)
if not ok then
    collectgarbage('collect')
    protectConfig(INI_PATH)
elseif not loaded and doesFileExist(INI_PATH) then
    blockedConfig[INI_PATH] = true
    print('[NexaOilBot] Cannot read config: ' .. INI_PATH)
end
ini = ok and type(loaded) == 'table' and loaded or {}
if type(ini.set) ~= 'table' then ini.set = {} end
for k, default in pairs(defaults.set) do
    local v = ini.set[k]
    if type(default) == 'boolean' then
        v = toBool(v, default)
    elseif type(default) == 'number' then
        v = tonumber(v)
        if not v or v ~= v or math.abs(v) == math.huge then v = default end
    else
        v = tostring(v or default)
    end
    ini.set[k] = v
end
ini.set.lastBarrels = nil
ini.set.hotkeyCode = math.floor(ini.set.hotkeyCode)
if ini.set.hotkeyCode < 1 or ini.set.hotkeyCode > 255 then ini.set.hotkeyCode = 0x58 end
ini.set.uiScale = math.floor(tonumber(ini.set.uiScale) or 2)
if ini.set.uiScale < 1 or ini.set.uiScale > 3 then ini.set.uiScale = 2 end
end
GPS.sortByOil = ini.set.sortByOil
local licenseKeyBuf = imgui.new.char[96](ini.set.licenseKey:sub(1, 95))

ffi.cdef[[
    unsigned long __stdcall GetCurrentProcessId(void);
    unsigned long __stdcall GetEnvironmentVariableA(const char*, char*, unsigned long);
    int __stdcall SetEnvironmentVariableA(const char*, const char*);
    int __stdcall MoveFileExA(const char *, const char *, unsigned long);
]]

local function writeConfig(path, text)
    if blockedConfig[path] then return false end
    local tmp = path .. '.' .. tonumber(k32.GetCurrentProcessId()) .. '.tmp'
    local file, err = io.open(tmp, 'wb')
    if file then
        local written, writeError = file:write(text)
        local closed, closeError = file:close()
        if written and closed and k32.MoveFileExA(tmp, path, 9) ~= 0 then return true end
        err = writeError or closeError or 'replace failed'
        os.remove(tmp)
    end
    print('[NexaOilBot] Config save failed: ' .. path .. ' (' .. tostring(err) .. ')')
    return false
end

function json(filePath)
    local c = {}
    function c:Save(t)
        local ok, raw = pcall(encodeJson, t)
        if not ok or type(raw) ~= 'string' or raw == '' then
            print('[NexaOilBot] Cannot encode chest statistics')
            return false
        end
        return writeConfig(JSON_PATH, raw)
    end
    function c:Load(defaults)
        local f = io.open(JSON_PATH, 'rb')
        if not f then
            if doesFileExist(JSON_PATH) then
                blockedConfig[JSON_PATH] = true
                print('[NexaOilBot] Cannot read config: ' .. JSON_PATH)
            end
            return defaults or {}
        end
        local raw = f:read('*a')
        f:close()
        if raw and raw:match('%S') then
            local ok, decoded = pcall(decodeJson, raw)
            if ok and type(decoded) == 'table' then
                for k, v in pairs(defaults or {}) do if decoded[k] == nil then decoded[k] = v end end
                return decoded
            end
            protectConfig(JSON_PATH)
        elseif not raw then
            blockedConfig[JSON_PATH] = true
            print('[NexaOilBot] Cannot read config: ' .. JSON_PATH)
        end
        return defaults or {}
    end
    return c
end

local OilHelperJSON = json('NexaOilBot.json'):Load({})

function saveIni()
    local lines = {}
    for section, entries in pairs(ini) do
        lines[#lines + 1] = '[' .. tostring(section) .. ']'
        for k, v in pairs(entries) do
            lines[#lines + 1] = tostring(k) .. ' = ' .. tostring(v)
        end
        lines[#lines + 1] = ''
    end
    return writeConfig(INI_PATH, table.concat(lines, '\r\n') .. '\r\n')
end

function save()
    local settingsSaved = saveIni()
    local casesSaved = json('NexaOilBot.json'):Save(OilHelperJSON)
    return settingsSaved and casesSaved
end

function ensureAllCases()
    local cleaned, byId = {}, {}
    local changed = false
    for _, entry in pairs(OilHelperJSON) do
        if type(entry) ~= 'table' then
            changed = true
        elseif entry.type ~= 'Case' then
            cleaned[#cleaned + 1] = entry
        else
            local id = tonumber(entry.larecID)
            if id and allCases[id] then
                local count = tonumber(entry.larecKolvo) or 0
                local cost = tonumber(entry.larecCost) or 0
                if count ~= count or math.abs(count) == math.huge then count = 0 end
                if cost ~= cost or math.abs(cost) == math.huge then cost = 0 end
                local name = tostring(allCases[id])
                if byId[id] then
                    byId[id].larecKolvo = byId[id].larecKolvo + count
                    if byId[id].larecCost == 0 then byId[id].larecCost = cost end
                    changed = true
                else
                    if entry.larecID ~= id or entry.larecKolvo ~= count or
                       entry.larecCost ~= cost or entry.larecName ~= name then changed = true end
                    entry.larecID, entry.larecKolvo, entry.larecCost, entry.larecName = id, count, cost, name
                    cleaned[#cleaned + 1] = entry
                    byId[id] = entry
                end
            else
                changed = true
            end
        end
    end
    for id, name in pairs(allCases) do
        if not byId[id] then
            cleaned[#cleaned + 1] = {type='Case', larecName=tostring(name), larecID=id, larecCost=0, larecKolvo=0}
            changed = true
        end
    end
    if changed then
        OilHelperJSON = cleaned
        json('NexaOilBot.json'):Save(OilHelperJSON)
    end
end

local intStats = {
    zaraz=0, zarmon=0, azSpent=0, azGained=0,
    moneySpent=0,
    waterMoneySpent=0,
    groundMoneySpent=0,
    waterZarmon=0,
    groundZarmon=0,
    stampSession=0, isBizListUpdate=0, bonusProc=0,
    groundOilMoney=153000, workModeType=1,
    lastBuyPrice=0, lastBuyWater=false,
}

DAY_STATS_PATH = CFG_DIR .. 'NexaOilBot_days.txt'
DAY_STATS = {}
DAY_VIEW_OFFSET = 0

local function dayKey(offset)
    return os.date('%Y-%m-%d', os.time() + (offset or 0) * 86400)
end

function dayStatsLoad()
    local f = io.open(DAY_STATS_PATH, 'rb')
    if not f then return end
    for line in f:lines() do
        local d, m, sp, ai, ao, st = line:match('^(%S+) (%-?%d+) (%-?%d+) (%-?%d+) (%-?%d+) (%-?%d+)$')
        if d then
            DAY_STATS[d] = {mon=tonumber(m), spent=tonumber(sp), azIn=tonumber(ai), azOut=tonumber(ao), stamps=tonumber(st)}
        end
    end
    f:close()
end

function dayStatsSave()
    local f = io.open(DAY_STATS_PATH, 'wb')
    if not f then return end
    for d, v in pairs(DAY_STATS) do
        f:write(string.format('%s %d %d %d %d %d\n', d, v.mon or 0, v.spent or 0, v.azIn or 0, v.azOut or 0, v.stamps or 0))
    end
    f:close()
end

function dayAdd(field, amount)
    amount = tonumber(amount) or 0
    if amount == 0 then return end
    local k = dayKey(0)
    DAY_STATS[k] = DAY_STATS[k] or {mon=0, spent=0, azIn=0, azOut=0, stamps=0}
    DAY_STATS[k][field] = (DAY_STATS[k][field] or 0) + amount
    pcall(dayStatsSave)
end

function statsAddMoneySpent(amount, isWater)
    amount = tonumber(amount) or 0
    if amount <= 0 then return end
    intStats.moneySpent = (intStats.moneySpent or 0) + amount
    dayAdd('spent', amount)
    ini.set.moneySpentAll = (tonumber(ini.set.moneySpentAll) or 0) + amount
    if isWater then
        intStats.waterMoneySpent = (intStats.waterMoneySpent or 0) + amount
        ini.set.waterMoneySpentAll = (tonumber(ini.set.waterMoneySpentAll) or 0) + amount
    else
        intStats.groundMoneySpent = (intStats.groundMoneySpent or 0) + amount
        ini.set.groundMoneySpentAll = (tonumber(ini.set.groundMoneySpentAll) or 0) + amount
    end
    pcall(saveIni)
end

function statsAddEarned(amount, isWater)
    amount = tonumber(amount) or 0
    if amount == 0 then return end
    intStats.zarmon = (intStats.zarmon or 0) + amount
    dayAdd('mon', amount)
    ini.set.allmon = (tonumber(ini.set.allmon) or 0) + amount
    if isWater then
        intStats.waterZarmon = (intStats.waterZarmon or 0) + amount
        ini.set.waterAllmon = (tonumber(ini.set.waterAllmon) or 0) + amount
    else
        intStats.groundZarmon = (intStats.groundZarmon or 0) + amount
        ini.set.groundAllmon = (tonumber(ini.set.groundAllmon) or 0) + amount
    end
    pcall(saveIni)
end

local boolStats = {objectcheck=false, movewin=false, workMode=false, needChangeStyle=false}

local AP = {
    active=false, tx=0, ty=0, tz=0, 
    lastStepT=0,
    smartLane=ini.set.apSmartLane, laneOffset=ini.set.apLaneOffset,
    latAccel=5.5, minSpeed=25,
    halfL = 2.2, halfW = 0.95,
    sizeFactor = 1.0, sizeModel = 0, sizeUpdateAt = 0,
    obstacleOffset = 0.0, obstacleDist = 999.0, obstacleModel = 0,
    _dbgOK = false, _dbgFail = false,
    waypoints = nil, wpIndex = 1, wpLocked = false,
    finalX = nil, finalY = nil, finalZ = nil,
}

local AP_CFG = {
    SAMPLE = 4.0,
    ARRIVE_DIST = 2.5,
}

local AP_SPEED = {
    directMax = 115,
    routeMax = 135,
    latAccel = 4.2,
    rigStopInset = 0,
}

function planSpeed(poly,i,limit)
    local best=limit
    local lastK=math.min(#poly-4,i+math.ceil(140/AP_CFG.SAMPLE))
    for k=i,lastK do
        local p1,p2,p3=poly[k],poly[k+2],poly[k+4]
        local a=d2(p1.x,p1.y,p2.x,p2.y); local b=d2(p2.x,p2.y,p3.x,p3.y); local c=d2(p1.x,p1.y,p3.x,p3.y)
        local cross=math.abs((p2.x-p1.x)*(p3.y-p1.y)-(p2.y-p1.y)*(p3.x-p1.x))
        if cross>0.01 then
            local R=(a*b*c)/(2*cross)
            local effLatAccel = AP_SPEED.latAccel / math.sqrt(AP.sizeFactor)
            local vs=math.sqrt(effLatAccel*R); local d=(k-i)*AP_CFG.SAMPLE
            best=math.min(best,math.sqrt(vs*vs+2*8.0*d)*3.6)
        end
    end
    return clamp(best, 8, limit)
end

function AP_GoTo(x,y,z,silent)
    AP.tx,AP.ty,AP.tz = x,y,z
    AP.lastStepT=os.clock(); AP.active=true
    if not AP.waypoints then AP.finalX, AP.finalY, AP.finalZ = x, y, z end
    pcall(setRaceCheckpoint, 4, AP.finalX or x, AP.finalY or y, AP.finalZ or z, 8.0)
    if not silent then msg('Автопилот -> {FF634F}'..string.format('%.0f, %.0f',x,y)) end
end

function getRigRouteEnds(route, rig)
    if not route or #route < 2 or not rig or not rig.x or not rig.y then
        return #route, 1
    end
    local first = route[1]
    local last = route[#route]
    local dFirst = d2(first.x, first.y, rig.x, rig.y)
    local dLast = d2(last.x, last.y, rig.x, rig.y)
    if dFirst < dLast then
        return 1, #route
    end
    return #route, 1
end

function sliceRouteToward(route, startIndex, endIndex)
    local result = {}
    local step = endIndex >= startIndex and 1 or -1
    for i = startIndex, endIndex, step do
        local p = route[i]
        result[#result + 1] = {x = p.x, y = p.y, z = p.z or 0}
    end
    return result
end

function insetRouteEnd(route, distance)
    return route
end

local FLY = {
    on = false,
    frames = nil,
    index = 1,
    elapsed = 0,
    lastTick = nil,
    reverse = false,
    name = '',
    car = nil,
    placed = false,
    lastX = 0, lastY = 0, lastZ = 0,
    positionRetries = 0,
    axisSign = nil,
    matrixRotation = false,
    getMatrix = nil,
    positionSetter = nil,
    landing = nil,
    peak = 0,
    poseError = 0,
}

local FLY_STEER, FLY_PITCH, FLY_GAS, FLY_BRAKE, FLY_HANDBRAKE = 0, 1, 16, 14, 6
local FLY_LOOK_L, FLY_LOOK_R = 5, 7

local function flyPad(id, val)
    pcall(setGameKeyState, id, val or 0)
end

local function flyReleasePad()
    for _, id in ipairs({FLY_STEER, FLY_PITCH, FLY_GAS, FLY_BRAKE, FLY_HANDBRAKE, FLY_LOOK_L, FLY_LOOK_R}) do
        flyPad(id, 0)
    end
end

local function flyAxis(value)
    local n = (value + 32768) % 65536 - 32768
    return math.max(-128, math.min(128, n))
end

local function flyMix(a, b, t) return a + (b - a) * t end

local function flyModelOrigin(car)
    return getOffsetFromCarInWorldCoords(car, 0, 0, 0)
end

function FLY.placeWith(setter, car, x, y, z)
    local bias = FLY.bias[setter] or 0
    setter(car, x, y, z - bias)
    local ax, ay, az = flyModelOrigin(car)
    local dz = az - z
    if (ax-x)^2 + (ay-y)^2 <= .05^2 and math.abs(dz) > .02 and math.abs(dz) <= 10
        and math.abs(bias + dz) <= 10 then
        setter(car, x, y, z - bias - dz)
        ax, ay, az = flyModelOrigin(car)
        if (ax-x)^2 + (ay-y)^2 + (az-z)^2 <= .05^2 then FLY.bias[setter] = bias + dz end
    end
    return ax, ay, az
end

local function flyPlace(car, x, y, z)
    local ax, ay, az = FLY.placeWith(FLY.positionSetter or setCarCoordinatesNoOffset or setCarCoordinates, car, x, y, z)
    if (ax-x)^2 + (ay-y)^2 <= .05^2 and math.abs(az - z) > .05 then
        pcall(function()
            local m = FLY.vehicleMatrix(car)
            local pos = m.pos
            pos.z = z
            m.pos = pos
        end)
        ax, ay, az = flyModelOrigin(car)
    end
    return ax, ay, az
end

function FLY.vehicleMatrix(car)
    if FLY.getMatrix == nil then
        local ok, lib = pcall(require, 'MoonAdditions')
        FLY.getMatrix = ok and type(lib) == 'table' and type(lib.get_vehicle_matrix) == 'function'
            and lib.get_vehicle_matrix or false
    end
    if FLY.getMatrix then return FLY.getMatrix(car) end
end

function FLY.measureSign(car)
    local half = math.sqrt(.5)
    setVehicleQuaternion(car, 0, 0, -half, half)
    local baseX = flyModelOrigin(car)
    local forwardX = getOffsetFromCarInWorldCoords(car, 0, 1, 0)
    return forwardX < baseX and -1 or 1
end

local function flyAxesMatch(car, fx, fy, fz, ux, uy, uz)
    local x, y, z = flyModelOrigin(car)
    local a, b, c = getOffsetFromCarInWorldCoords(car, 0, 1, 0)
    local d, e, f = getOffsetFromCarInWorldCoords(car, 0, 0, 1)
    return (a-x-fx)^2 + (b-y-fy)^2 + (c-z-fz)^2 < .003^2
        and (d-x-ux)^2 + (e-y-uy)^2 + (f-z-uz)^2 < .003^2
end

local function flyApplyRotation(car, x, y, z, w)
    local fx, fy, fz = 2*(x*y + w*z), 1 - 2*(x*x + z*z), 2*(y*z - w*x)
    local ux, uy, uz = 2*(x*z - w*y), 2*(y*z + w*x), 1 - 2*(x*x + y*y)
    if not FLY.matrixRotation then
        local s = -FLY.axisSign
        setVehicleQuaternion(car, s * x, s * y, s * z, w)
        if flyAxesMatch(car, fx, fy, fz, ux, uy, uz) then return true end
    end
    local matrix = FLY.vehicleMatrix(car)
    if not matrix then return false end
    local pos = matrix.pos
    matrix:set(1 - 2*(y*y + z*z), 2*(x*y - w*z), 2*(x*z + w*y),
        fx, fy, fz, ux, uy, uz, pos.x, pos.y, pos.z)
    if not flyAxesMatch(car, fx, fy, fz, ux, uy, uz) then return false end
    FLY.matrixRotation = true
    return true
end

local function flySetVelocity(car, vx, vy, vz)
    local speed = math.sqrt(vx*vx + vy*vy + vz*vz)
    if speed > 1e-7 then
        local w = speed + vy
        local x, z = -vz, vx
        if w < 1e-10 * speed then x, z, w = 0, 1, 0 end
        local n = math.sqrt(x*x + z*z + w*w)
        if not flyApplyRotation(car, x / n, 0, z / n, w / n) then return false end
    end
    setCarForwardSpeed(car, 60 * speed)
    return true
end

local function flyReverseFrames(frames)
    local r = {}
    local n = #frames
    for i = n, 1, -1 do
        local f = frames[i]
        local prev = frames[math.min(n, i + 1)]
        local timer = (i == n) and (frames[2] and frames[2].timer or 20) or (frames[i + 1] and frames[i + 1].timer or 20)
        r[#r + 1] = {
            x = f.x, y = f.y, z = f.z,
            sx = -(f.sx or 0), sy = -(f.sy or 0), sz = -(f.sz or 0),
            qw = -f.qz, qx = f.qy, qy = -f.qx, qz = f.qw,
            keys = f.keys or 0, lr = -(f.lr or 0), ud = -(f.ud or 0), lean = f.lean or 0,
            timer = timer, station = f.station or 0,
        }
    end
    return r
end

function FLY.stop(reason)
    if not FLY.on then return end
    FLY.on = false
    flyReleasePad()
    FLY.frames = nil
    FLY.landing = nil
    FLY.lastTick = nil
    AP.flyMode = false
    if reason then msg(tostring(reason)) end
end

function FLY.play(frames, reverse, label)
    if not frames or #frames < 2 then
        msg('{FF634F}Нет кадров маршрута для полёта')
        return false
    end
    if not isCharInAnyCar(PLAYER_PED) then
        msg('{FF634F}Нужен дирижабль')
        return false
    end
    local car = storeCarCharIsInNoSave(PLAYER_PED)
    if not car or not doesVehicleExist(car) then return false end
    if type(setVehicleQuaternion) ~= 'function' or type(setCarForwardSpeed) ~= 'function' then
        msg('{FF634F}Нет setVehicleQuaternion / setCarForwardSpeed для точного полёта')
        return false
    end
    FLY.stop()
    local src = reverse and flyReverseFrames(frames) or frames
    local copy = {}
    for i = 1, #src do copy[i] = src[i] end
    FLY.frames = copy
    FLY.index = 1
    FLY.elapsed = 0
    FLY.lastTick = nil
    FLY.reverse = reverse and true or false
    FLY.name = label or (reverse and 'back' or 'to_rig')
    FLY.car = car
    OWN.car = car
    FLY.placed = false
    FLY.positionRetries = 0
    FLY.axisSign = nil
    FLY.bias = {}
    FLY.matrixRotation = false
    FLY.landing = nil
    FLY.peak = 0
    FLY.poseError = 0
    FLY.on = true
    AP.flyMode = true
    AP.active = true
    AP.waypoints = nil
    pcall(switchCarEngine, car, true)
    pcall(freezeCarPosition, car, false)
    local first = copy[1]
    flyPlace(car, first.x, first.y, first.z)
    FLY.lastX, FLY.lastY, FLY.lastZ = first.x, first.y, first.z
    msg(string.format('{32CD32}Полёт exact: %s, %d кадров%s',
        FLY.name, #copy, reverse and ' (обратно)' or ''))
    return true
end

function FLY.tick()
    if not FLY.on or not FLY.frames then return end
    if not isCharInAnyCar(PLAYER_PED) then
        FLY.stop('{FFD700}Полёт остановлен: вышли из дирижабля')
        return
    end
    local car = storeCarCharIsInNoSave(PLAYER_PED)
    if car ~= FLY.car or not doesVehicleExist(car) then
        FLY.stop('{FFD700}Полёт остановлен: сменился транспорт')
        return
    end
    if sampIsChatInputActive() or sampIsDialogActive() or isPauseMenuActive() then
        flyReleasePad()
        FLY.lastTick = nil
        return
    end

    local frames = FLY.frames
    local now = getGameTimer and getGameTimer() or math.floor(os.clock() * 1000)
    local dt = 0
    if FLY.lastTick then
        local delta = now - FLY.lastTick
        if delta < 0 then delta = 0 end
        if delta > 1500 then
            FLY.lastTick = now
            return
        end
        dt = delta / 1000
        if FLY.positionRetries == 0 then
            FLY.elapsed = FLY.elapsed + delta
        end
    end
    FLY.lastTick = now

    if FLY.landing then
        local last = frames[#frames]
        local x, y, z = flyModelOrigin(car)
        local dist = math.sqrt((x-last.x)^2+(y-last.y)^2+(z-last.z)^2)
        FLY.landing.elapsed = (FLY.landing.elapsed or 0) + dt
        if dist <= 2.5 or FLY.landing.elapsed >= 2.5 then
            flyReleasePad()
            FLY.on = false
            AP.flyMode = false
            AP.active = false
            AP._flyArrived = true
            AP._waterArrived = true
            AP._pierArrived = true
            msg(string.format('{32CD32}Посадка exact, до точки %.1fм', dist))
        end
        return
    end

    while FLY.index < #frames do
        local nextF = frames[FLY.index + 1]
        local need = (nextF and nextF.timer) or 20
        if need < 1 then need = 20 end
        if FLY.elapsed < need then break end
        FLY.elapsed = FLY.elapsed - need
        FLY.index = FLY.index + 1
    end

    local a = frames[FLY.index]
    local b = frames[FLY.index + 1]
    local ending = b == nil
    local t = 0
    if b and b.timer and b.timer > 0 then
        t = math.max(0, math.min(1, FLY.elapsed / b.timer))
    end
    b = b or a

    local x = flyMix(a.x, b.x, t)
    local y = flyMix(a.y, b.y, t)
    local z = flyMix(a.z, b.z, t)
    local setX, setY, setZ = flyPlace(car, x, y, z)
    local err = math.sqrt((setX-x)^2+(setY-y)^2+(setZ-z)^2)
    if err > 1 then
        FLY.positionRetries = FLY.positionRetries + 1
        if FLY.positionRetries > 3 then
            FLY.stop(string.format('{FF634F}Exact: клиент не принял позицию (err %.1fм)', err))
            return
        end
        flyReleasePad()
        return
    end
    FLY.positionRetries = 0
    if not FLY.axisSign then FLY.axisSign = FLY.measureSign(car) end

    local velocityOK = true
    if ending then
        setCarForwardSpeed(car, 0)
    else
        velocityOK = flySetVelocity(car, flyMix(a.sx, b.sx, t), flyMix(a.sy, b.sy, t), flyMix(a.sz, b.sz, t))
    end
    local sign = a.qx*b.qx + a.qy*b.qy + a.qz*b.qz + a.qw*b.qw < 0 and -1 or 1
    local qx = flyMix(a.qx, sign * b.qx, t)
    local qy = flyMix(a.qy, sign * b.qy, t)
    local qz = flyMix(a.qz, sign * b.qz, t)
    local qw = flyMix(a.qw, sign * b.qw, t)
    local nq = math.sqrt(qx*qx+qy*qy+qz*qz+qw*qw)
    if nq > 1e-6 then qx,qy,qz,qw = qx/nq,qy/nq,qz/nq,qw/nq end
    if not flyApplyRotation(car, qx, qy, qz, qw) or not velocityOK then
        FLY.stop('{FF634F}Не удалось выставить оси дирижабля. Проверь MoonAdditions.dll')
        return
    end

    if ending then
        flyReleasePad()
        FLY.placed = true
        FLY.landing = { elapsed = 0 }
        return
    end

    flyPad(FLY_STEER, flyAxis(a.lr or 0))
    flyPad(FLY_PITCH, flyAxis(a.ud or 0))
    local keys = a.keys or 0
    flyPad(FLY_GAS, bit.band(keys, 8) ~= 0 and 255 or 0)
    flyPad(FLY_BRAKE, bit.band(keys, 32) ~= 0 and 255 or 0)
    flyPad(FLY_HANDBRAKE, bit.band(keys, 128) ~= 0 and 255 or 0)
    flyPad(FLY_LOOK_L, bit.band(keys, 256) ~= 0 and 255 or 0)
    flyPad(FLY_LOOK_R, bit.band(keys, 64) ~= 0 and 255 or 0)

    FLY.placed = true
    FLY.lastX, FLY.lastY, FLY.lastZ = setX, setY, setZ
    FLY.poseError = err
end


function AP_GoToRig(rig, silent)
    local route = RIG_ROUTES and RIG_ROUTES[rig.bizNumber]
    AP.waypoints = nil
    AP.wpIndex = 1
    AP.wpLocked = false
    AP.routeMode = "forward"
    AP.turnPending = false
    AP.turn = nil
    AP.afterWaypointsTarget = nil
    AP._chainPierRoute = false
    FLY.stop()

    if route and #route >= 2 then
        local last = route[#route]
        AP.finalX, AP.finalY, AP.finalZ = last.x, last.y, last.z
        if not FLY.play(route, false, 'rig#' .. tostring(rig.bizNumber)) then
            AP_GoTo(last.x, last.y, last.z or 0, silent)
        elseif not silent then
            msg(string.format('К вышке #%d: exact-полёт %d кадров', rig.bizNumber, #route))
        end
    else
        AP.finalX, AP.finalY, AP.finalZ = rig.x, rig.y, rig.z
        AP_GoTo(rig.x, rig.y, rig.z or 0, silent)
        if not silent then
            msg(string.format('К вышке #%d: нет .route', rig.bizNumber))
        end
    end
end

function AP_LeaveRig(rig, tx, ty, tz, silent)
    tx = tx or PIER_COORDS.x
    ty = ty or PIER_COORDS.y
    tz = tz or PIER_COORDS.z
    local route = RIG_ROUTES and RIG_ROUTES[rig and rig.bizNumber]
    AP.waypoints = nil
    AP.wpIndex = 1
    AP.wpLocked = false
    AP.routeMode = "reverse"
    AP.afterWaypointsTarget = nil
    AP.turnPending = false
    AP.turn = nil
    AP._chainPierRoute = false
    FLY.stop()

    if route and #route >= 2 then
        local pier = route[1]
        AP.finalX, AP.finalY, AP.finalZ = pier.x, pier.y, pier.z or tz
        if not FLY.play(route, true, 'pier<-#' .. tostring(rig.bizNumber)) then
            AP_GoTo(pier.x, pier.y, pier.z or tz, silent)
        elseif not silent then
            msg(string.format('С вышки #%d -> пирс: exact обратно %d кадров',
                rig.bizNumber, #route))
        end
    else
        AP.finalX, AP.finalY, AP.finalZ = tx, ty, tz
        AP_GoTo(tx, ty, tz, silent)
        if not silent then
            msg('{FFD700}Нет .route — летим к пирсу напрямую')
        end
    end
end

function AP_GoToPier(silent)
    local tx, ty, tz = PIER_COORDS.x, PIER_COORDS.y, PIER_COORDS.z
    AP.afterWaypointsTarget = nil
    AP._skipDrawUntil = os.clock() + 0.8
    AP.routeMode = "direct"
    if not PIER_ROUTE or #PIER_ROUTE < 2 then
        AP.waypoints = nil; AP.wpIndex = 1; AP.wpLocked = false
        AP.finalX, AP.finalY, AP.finalZ = tx, ty, tz
        AP_GoTo(tx, ty, tz, silent)
        return
    end

    local px, py = getCharCoordinates(PLAYER_PED)
    local nearI, nearD = nearestRouteIndex(PIER_ROUTE, px, py)
    local slice = {}
    for i = nearI, #PIER_ROUTE do slice[#slice + 1] = PIER_ROUTE[i] end

    if #slice < 2 then
        AP.waypoints = nil; AP.wpIndex = 1; AP.wpLocked = false
        AP.finalX, AP.finalY, AP.finalZ = tx, ty, tz
        AP_GoTo(tx, ty, tz, silent)
        return
    end

    AP.waypoints = slice
    AP.wpIndex = 1
    AP.wpLocked = (nearD < 22.0)
    AP.routeMode = "forward"
    AP.afterWaypointsTarget = {x = tx, y = ty, z = tz}
    local first, last = slice[1], slice[#slice]
    AP.finalX, AP.finalY, AP.finalZ = last.x, last.y, last.z
    AP_GoTo(first.x, first.y, first.z, true)
    if not silent then
        msg(string.format('К пирсу: маршрут %d точек (вход #%d, %.0fм)',
            #slice, nearI, nearD))
    end
end

local ap, runHeli, stopAP

function AP_Stop(silent)
    if FLY and FLY.on then FLY.stop() end
    if ap and ap.on then pcall(stopAP) end
    AP.active=false
    AP.turnPending=false; AP.turn=nil
    AP.waypoints=nil; AP.wpIndex=1; AP.wpLocked=false
    setGameKeyState(16,0); setGameKeyState(14,0); setGameKeyState(0,0)
    pcall(setRaceCheckpoint, 0, 0, 0, 0, 0)
    if doesCharExist(PLAYER_PED) and isCharInAnyCar(PLAYER_PED) then
        local car = storeCarCharIsInNoSave(PLAYER_PED)
        if car and doesVehicleExist(car) then
            pcall(freezeCarPosition, car, false)
        end
    end
    if not silent then msg('Автопилот остановлен') end
end

local function currentDrive(generation)
    return CYCLE.enabled and CYCLE.generation == generation
end

local function clearDoorTask()
    if OWN.doorTask then
        OWN.doorTask = nil
        if doesCharExist(PLAYER_PED) and not isCharInAnyCar(PLAYER_PED) then
            taskStandStill(PLAYER_PED, 120)
        end
    end
end

local function doorsLocked(car)
    local lock = getCarDoorLockStatus(car)
    return lock == 2 or lock == 3 or lock == 4
end

local function releaseFootKeys()
    for _, k in ipairs({0, 1, 16, 21}) do setGameKeyState(k, 0) end
end

local VK_LOCK = 0x4C
local function pressEnterExit()
    setGameKeyState(15, 255)
    wait(50)
    setGameKeyState(15, 0)
end

function AP_ExitCar()
    local generation = CYCLE.generation
    if not currentDrive(generation) then return false end
    if not isCharInAnyCar(PLAYER_PED) then return true end
    local car = storeCarCharIsInNoSave(PLAYER_PED)
    if not doesVehicleExist(car) then return false end
    OWN.car = car
    OWN.expectedVehicleExit = true
    OWN.vehicleExitEventAt = 0
    releaseFootKeys()
    pcall(setCarForwardSpeed, car, 0)
    do
        local ok, model = pcall(getCarModel, car)
        if ok and model == 9200 then
            OWN.phantom = car
            pcall(setCarCollision, car, false)
            pcall(freezeCarPosition, car, true)
        end
    end
    if OWN.isFrozen and OWN.isFrozen() then
        local freezeDeadline = os.clock() + 6
        while currentDrive(generation) and OWN.isFrozen() and os.clock() < freezeDeadline do
            wait(100)
        end
        if not currentDrive(generation) then
            OWN.expectedVehicleExit = false
            return false
        end
        if not isCharInAnyCar(PLAYER_PED) then
            OWN.expectedVehicleExit = false
            return true
        end
    end

    wait(400)
    if not currentDrive(generation) or not doesVehicleExist(car) then
        OWN.expectedVehicleExit = false
        return false
    end
    if not (sampIsDialogActive() or sampIsChatInputActive()) then
        print('[NexaOilBot] выход: F')
        pressEnterExit()
    end

    local deadline = os.clock() + 7
    local triedTask = false
    while currentDrive(generation) and os.clock() < deadline do
        if not isCharInAnyCar(PLAYER_PED) then
            print('[NexaOilBot] выход: клиент вне ТС')
            OWN.expectedVehicleExit = false
            OWN.vehicleExitEventAt = 0
            wait(250)
            return true
        end
        if OWN.vehicleExitEventAt and OWN.vehicleExitEventAt > 0 and not isCharInAnyCar(PLAYER_PED) then
            OWN.expectedVehicleExit = false
            wait(200)
            return true
        end
        if not triedTask and os.clock() > (deadline - 7 + 1.5) then
            triedTask = true
            print('[NexaOilBot] выход: fallback taskLeaveCar')
            pcall(taskLeaveCar, PLAYER_PED, car)
        end
        wait(100)
    end

    OWN.expectedVehicleExit = false
    OWN.vehicleExitEventAt = 0
    if currentDrive(generation) then
        msg('Высадка: не вышел из дирижабля за 7 секунд')
    end
    return false
end

function AP_EnterCar()
    local generation = CYCLE.generation
    local car = findOwnCar()
    if not currentDrive(generation) or not car then return false end
    local function driver()
        return doesVehicleExist(car) and isCharInAnyCar(PLAYER_PED)
            and storeCarCharIsInNoSave(PLAYER_PED) == car and getDriverOfCar(car) == PLAYER_PED
    end
    if isCharInAnyCar(PLAYER_PED) then return driver() end
    local ex, ey, ez = getOffsetFromCarInWorldCoords(car, -1.9, 0.7, 0)
    moveTo(ex, ey, ez, 10000, 0.7, function() return not isCharInAnyCar(PLAYER_PED) end, true)
    if not currentDrive(generation) or not doesVehicleExist(car) then return false end
    releaseFootKeys()
    local deadline = os.clock() + 19
    local nextF, nextL = 0, 0
    while currentDrive(generation) and os.clock() < deadline and doesVehicleExist(car) do
        if isCharInAnyCar(PLAYER_PED) then
            wait(300)
            return driver()
        end
        if OWN.isFrozen() then
            nextF = os.clock() + 0.5
        elseif doorsLocked(car) then
            if os.clock() >= nextL then
                if windowKeys.tap(VK_LOCK) then
                    msg('Посадка: дверь закрыта, нажал L, жду открытия')
                    nextL = os.clock() + 4.0
                else
                    nextL = os.clock() + 0.3
                end
            end
        elseif os.clock() >= nextF then
            if sampIsDialogActive() or sampIsChatInputActive() then
                nextF = os.clock() + 0.5
            else
                pressEnterExit()
                nextF = os.clock() + 4.5
            end
        end
        wait(100)
    end
    if currentDrive(generation) then
        if driver() then return true end
        msg(doorsLocked(car) and 'Посадка: дверь так и не открылась'
            or 'Посадка: не удалось сесть по F')
    end
    return false
end
function findOwnCar()
    if OWN.car and doesVehicleExist(OWN.car) then
        local px, py = getCharCoordinates(PLAYER_PED)
        local vx, vy = getCarCoordinates(OWN.car)
        if vx and d2(px, py, vx, vy) < 80.0 then return OWN.car end
    end
    return nil
end

function unlockOwnCar(car)
    if not car or not doesVehicleExist(car) then return end
    pcall(freezeCarPosition, car, false)
end

function rigsSorted()
    local px,py=getCharCoordinates(1); local list={}
    for _,rig in ipairs(WATER_RIGS) do
        list[#list+1]={rig=rig,bizNumber=rig.bizNumber,distance=getDistanceBetweenCoords2d(px,py,rig.x,rig.y),liters=rig.liters,max=rig.max,owner=rig.owner,pct=(rig.liters and rig.max and rig.max>0) and (rig.liters/rig.max) or nil}
    end
    if GPS.sortByOil then
        table.sort(list,function(a,b)
            local aH,bH=a.liters~=nil,b.liters~=nil
            if aH and not bH then return true end
            if bH and not aH then return false end
            if aH and bH and a.liters~=b.liters then return a.liters>b.liters end
            return a.distance<b.distance
        end)
    else table.sort(list,function(a,b) return a.distance<b.distance end) end
    return list
end

function AP_FindNearestWaterRig(minDist,preferFull)
    local px,py=getCharCoordinates(1); minDist=minDist or 0
    local best,bestScore=nil,-1e9
    local now=os.clock()
    local skipId=CYCLE.rig and CYCLE.rig.bizNumber
    for _,rig in ipairs(WATER_RIGS) do
        if rig._emptyUntil and now < rig._emptyUntil then
        else
            local d=d2(px,py,rig.x,rig.y)
            if d>minDist then
                local score
                if preferFull and rig.liters and rig.max then
                    if rig.liters >= 500 then score=rig.liters*1000-d else score=-1e6-d end
                else score=-d end
                if skipId and rig.bizNumber == skipId and (tonumber(rig.liters) or 0) < 500 then
                    score = score - 1e7
                end
                if score>bestScore then bestScore,best=score,rig end
            end
        end
    end
    return best
end

function updateCarSize()
    local now = os.clock()
    if now - AP.sizeUpdateAt < 0.7 then return end
    AP.sizeUpdateAt = now
    if not isCharInAnyCar(PLAYER_PED) then return end
    local car = storeCarCharIsInNoSave(PLAYER_PED)
    if not car or not doesVehicleExist(car) then return end
    local sz = getVehicleSize(car)
    if not sz then return end
    AP.halfL = sz.halfL; AP.halfW = sz.halfW; AP.sizeModel = sz.model
    local fL = sz.halfL / 2.2; local fW = sz.halfW / 0.95
    AP.sizeFactor = math.max(1.0, math.max(fL * 0.75 + fW * 0.25, 1.0))
    if AP.sizeFactor > 6.0 then AP.sizeFactor = 6.0 end
end

function isPointClearOfVehicles(x, y, myCar, excludeEnt, radius)
    radius = radius or OBSTACLE_SIDE_CLEAR
    local r2 = radius * radius
    local okV, vehicles = pcall(getAllVehicles)
    if okV and vehicles then
        for _, v in ipairs(vehicles) do
            if v ~= myCar and v ~= excludeEnt and doesVehicleExist(v) then
                local vx, vy = getCarCoordinates(v)
                if vx then
                    local dx, dy = vx - x, vy - y
                    if dx*dx + dy*dy < r2 then return false end
                end
            end
        end
    end
    for handle, data in pairs(OBSTACLE_COORDS) do
        if handle ~= excludeEnt then
            local dx, dy = data.x - x, data.y - y
            if dx*dx + dy*dy < r2 then return false end
        end
    end
    return true
end

function getCurrentCarBox(car, x, y, heading)
    local halfW = AP.halfW or 1.0
    local halfL = AP.halfL or 2.2
    if car then
        local okS, size = pcall(getVehicleSize, car)
        if okS and size then
            halfW = tonumber(size.halfW) or halfW
            halfL = tonumber(size.halfL) or halfL
        end
    end
    return makeOBB(x, y, heading, halfW + 0.25, halfL + 0.35)
end

function collectNearbyBoxes(cx, cy, myCar, radius)
    radius = radius or 140.0
    local r2 = radius * radius
    local statics, cars = {}, {}

    for _, data in pairs(OBSTACLE_COORDS) do
        local b = data.box
        if b then
            local dx, dy = b.x - cx, b.y - cy
            if dx*dx + dy*dy < r2 then statics[#statics + 1] = b end
        end
    end

    local okV, vehicles = pcall(getAllVehicles)
    if okV and type(vehicles) == 'table' then
        for _, v in ipairs(vehicles) do
            if v and v ~= myCar and doesVehicleExist(v) then
                local okC, vx, vy = pcall(getCarCoordinates, v)
                if okC and vx and vy then
                    local dx, dy = vx - cx, vy - cy
                    if dx*dx + dy*dy < r2 then
                        local vh = 0
                        local okH, value = pcall(getCarHeading, v)
                        if okH and finiteNumber(value) then vh = value end
                        cars[#cars + 1] = getCurrentCarBox(v, vx, vy, vh)
                    end
                end
            end
        end
    end
    return statics, cars
end

function isCarBoxPositionClear(x, y, heading, myCar, statics, cars)
    if not statics then statics, cars = collectNearbyBoxes(x, y, myCar) end
    local carBox = getCurrentCarBox(myCar, x, y, heading)

    for _, box in ipairs(statics) do
        if obbIntersects(carBox, box, 0.25) then return false end
    end
    for _, other in ipairs(cars or {}) do
        if obbIntersects(carBox, other, 0.35) then return false end
    end
    return true
end

function inFrontOfCam(px, py, pz)
    if type(getActiveCameraCoordinates) ~= "function" or type(getActiveCameraPointAt) ~= "function" then return true end
    local okc, cxx, cyy, czz = pcall(getActiveCameraCoordinates)
    local okt, txx, tyy, tzz = pcall(getActiveCameraPointAt)
    if not (okc and okt and cxx and txx) then return true end
    local fxx, fyy, fzz = txx-cxx, tyy-cyy, tzz-czz
    local vxx, vyy, vzz = px-cxx, py-cyy, pz-czz
    return (fxx*vxx + fyy*vyy + fzz*vzz) > 0.0
end

function _finite3(x, y, z)
    return type(x) == "number" and type(y) == "number" and type(z) == "number"
        and x == x and y == y and z == z
        and math.abs(x) < 50000 and math.abs(y) < 50000 and math.abs(z) < 5000
end

function draw3DLine(sx, sy, sz, ex, ey, ez, color, thickness)
    if not _finite3(sx, sy, sz) or not _finite3(ex, ey, ez) then return end
    local okFront, front = pcall(function()
        return inFrontOfCam(sx, sy, sz) and inFrontOfCam(ex, ey, ez)
    end)
    if not okFront or not front then return end
    local ok1, a1, b1, c1 = pcall(convert3DCoordsToScreen, sx, sy, sz)
    local ok2, a2, b2, c2 = pcall(convert3DCoordsToScreen, ex, ey, ez)
    if not ok1 or not ok2 then return end
    local x1, y1, x2, y2
    if type(a1) == "boolean" then
        if not a1 then return end
        x1, y1 = b1, c1
    else
        x1, y1 = a1, b1
    end
    if type(a2) == "boolean" then
        if not a2 then return end
        x2, y2 = b2, c2
    else
        x2, y2 = a2, b2
    end
    if type(x1) ~= "number" or type(y1) ~= "number" or type(x2) ~= "number" or type(y2) ~= "number" then return end
    if x1 ~= x1 or y1 ~= y1 or x2 ~= x2 or y2 ~= y2 then return end
    pcall(renderDrawLine, x1, y1, x2, y2, thickness or 3.0, color or 0xFFFFFFFF)
end

EXPORTS = EXPORTS or {}

function EXPORTS.nexaOilLinePreview()
    if not AP.active or (ap and (ap.on or AP.flyMode)) then return '' end
    if not doesCharExist(PLAYER_PED) or not isCharInAnyCar(PLAYER_PED) then return '' end
    local car = storeCarCharIsInNoSave(PLAYER_PED)
    if not car or not doesVehicleExist(car) then return '' end
    local cx, cy, cz = getCarCoordinates(car)
    local kind, path, first
    if AP.wpLocked and AP.waypoints and #AP.waypoints >= 2 then
        kind, path, first = 'recorded', AP.waypoints, AP.wpIndex
    else
        local target = AP.waypoints and AP.waypoints[1] or {x=AP.tx, y=AP.ty, z=AP.tz}
        return encodeJson({kind='direct', points={{x=cx, y=cy, z=cz},
            {x=target.x, y=target.y, z=target.z}}})
    end
    first = math.max(1, math.min(first or 1, #path - 1))
    local points = {}
    for i = first, math.min(first + 127, #path) do
        local point = path[i]
        points[#points + 1] = {x=point.x, y=point.y, z=point.z}
    end
    return encodeJson({kind=kind, points=points})
end

function AP_DriveToPoint(cx, cy, heading, speed, tx, ty)
    local dist = d2(cx, cy, tx, ty)
    local h_rad = math.rad(heading)
    local car = nil
    if isCharInAnyCar(PLAYER_PED) then car = storeCarCharIsInNoSave(PLAYER_PED) end
    local px, py = tx, ty
    local fx, fy = -math.sin(h_rad), math.cos(h_rad)
    local dx, dy = px - cx, py - cy
    local alpha = math.atan2(fx * dy - fy * dx, fx * dx + fy * dy)
    local gain = 1.6 / (1 + (speed / 3.6) / 30)
    setGameKeyState(0, math.floor(clamp(-alpha * gain, -1, 1) * 127 + 0.5))

    local targetSpd =
        dist < 12 and 22 or
        dist < 25 and 40 or
        dist < 50 and 65 or
        AP_SPEED.directMax
    if math.abs(alpha) > 0.9 then targetSpd = math.min(targetSpd, 16) end
    if math.abs(alpha) > 1.5 then targetSpd = math.min(targetSpd, 10) end
    if speed < targetSpd - 3 then setGameKeyState(16, 255); setGameKeyState(14, 0)
    elseif speed > targetSpd + 3 then setGameKeyState(16, 0); setGameKeyState(14, 180)
    else setGameKeyState(16, 90); setGameKeyState(14, 0) end
end

function AP_FollowWaypoints(cx, cy, heading, speed)
    local wps = AP.waypoints
    if not wps or #wps == 0 then return false end
    if not AP.wpLocked then
        if d2(cx, cy, wps[1].x, wps[1].y) < 25.0 then
            AP.wpIndex = 1; AP.wpLocked = true
        else
            return false
        end
    end

    local last = wps[#wps]
    local revMode = (AP.routeMode == "reverse" and AP.afterWaypointsTarget ~= nil)
    local arriveDist = revMode and 3.5 or AP_CFG.ARRIVE_DIST
    if d2(cx, cy, last.x, last.y) < arriveDist then
        if AP.routeMode == "reverse" and AP.afterWaypointsTarget then
            local t = AP.afterWaypointsTarget
            AP.waypoints = nil; AP.wpIndex = 1; AP.wpLocked = false
            AP.afterWaypointsTarget = nil
            if AP._chainPierRoute and PIER_ROUTE and #PIER_ROUTE >= 2 then
                AP._chainPierRoute = false
                AP._skipDrawUntil = os.clock() + 1.0
                msg('Взлёт с вышки -> обратный маршрут к пирсу')
                AP_GoToPier(true)
            else
                AP.routeMode = "direct"
                AP.finalX, AP.finalY, AP.finalZ = t.x, t.y, t.z
                AP_GoTo(t.x, t.y, t.z, true)
                msg('С маршрута -> дотягиваем к пирсу')
            end
            return true
        end
        if AP.routeMode == "forward" and AP.afterWaypointsTarget then
            local t = AP.afterWaypointsTarget
            AP.waypoints = nil; AP.wpIndex = 1; AP.wpLocked = false
            AP.afterWaypointsTarget = nil
            local distPier = d2(cx, cy, t.x, t.y)
            if distPier < 25.0 then
                AP.finalX, AP.finalY, AP.finalZ = t.x, t.y, t.z
                AP_Stop(true)
                msg('Маршрут пройден — стоп у пирса')
                AP._pierArrived = true
            else
                AP.routeMode = "direct"
                AP.finalX, AP.finalY, AP.finalZ = t.x, t.y, t.z
                AP.tx, AP.ty, AP.tz = t.x, t.y, t.z
                AP.active = true
                msg(string.format('Маршрут пройден -> дотяжка к пирсу (%.0fм)', distPier))
            end
            return true
        end
        AP_Stop(true)
        return true
    end
    local searchAhead = clamp(math.floor((speed / 3.6) * 1.8 / 3.5) + 12, 12, 55)
    local searchEnd = math.min(#wps - 1, AP.wpIndex + searchAhead)
    local bestI, bestD = AP.wpIndex, 1e9
    for i = math.max(1, AP.wpIndex - 1), searchEnd do
        local a, b = wps[i], wps[i + 1]
        local vx, vy = b.x - a.x, b.y - a.y
        local len2 = vx*vx + vy*vy
        if len2 > 0.01 then
            local t = clamp(((cx-a.x)*vx + (cy-a.y)*vy) / len2, 0.0, 1.0)
            local qx, qy = a.x + vx*t, a.y + vy*t
            local dd = d2(cx, cy, qx, qy)
            if dd < bestD then bestD, bestI = dd, i end
        end
    end
    if bestD < 28.0 and bestI > AP.wpIndex then AP.wpIndex = bestI end

    local distToEnd = d2(cx, cy, last.x, last.y)
    local look = clamp(8.0 + (speed / 3.6) * 0.34, 8.0, 30.0)
    if distToEnd < 65.0 then look = math.min(look, math.max(5.0, distToEnd * 0.40)) end
    local aimI, acc = AP.wpIndex, 0.0
    while aimI < #wps do
        local a, b = wps[aimI], wps[math.min(aimI + 1, #wps)]
        acc = acc + d2(a.x, a.y, b.x, b.y)
        if acc >= look then break end
        aimI = aimI + 1
    end
    local wp = wps[math.min(aimI, #wps)]
    local car = nil
    if isCharInAnyCar(PLAYER_PED) then car = storeCarCharIsInNoSave(PLAYER_PED) end
    local h = math.rad(heading)
    local px, py = wp.x, wp.y
    local fx, fy = -math.sin(h), math.cos(h)
    local dx, dy = px - cx, py - cy
    local alpha = math.atan2(fx * dy - fy * dx, fx * dx + fy * dy)
    local steerGain = 1.55 / (1.0 + (speed / 3.6) / 38.0)
    setGameKeyState(0, math.floor(clamp(-alpha * steerGain, -1, 1) * 127 + 0.5))
    local targetSpeed = planSpeed(wps, AP.wpIndex, AP_SPEED.routeMax)
    local remainForBrake = math.max(0.0, distToEnd - 4.0)
    local endCap = math.sqrt(2.0 * 7.0 * remainForBrake) * 3.6
    targetSpeed = math.min(targetSpeed, math.max(8.0, endCap))

    if speed < targetSpeed - 5.0 then
        setGameKeyState(16, 255); setGameKeyState(14, 0)
    elseif speed > targetSpeed + 4.0 then
        setGameKeyState(16, 0); setGameKeyState(14, 180)
    else
        setGameKeyState(16, 150); setGameKeyState(14, 0)
    end
    return true
end

function AP_TurnAround(car, cx, cy, heading, speed)
    local wps = AP.waypoints
    if not wps or #wps == 0 then AP.turnPending = false; AP.turn = nil; return false end
    local T = AP.turn
    if not T then T = {leg = 0, dir = 1, sx = cx, sy = cy, t0 = os.clock()}; AP.turn = T end
    local tgt = wps[#wps]
    for i = 1, #wps do
        if d2(cx, cy, wps[i].x, wps[i].y) >= 10.0 then tgt = wps[i]; break end
    end
    local h = math.rad(heading)
    local fx, fy = -math.sin(h), math.cos(h)
    local alpha = math.atan2(fx * (tgt.y - cy) - fy * (tgt.x - cx), fx * (tgt.x - cx) + fy * (tgt.y - cy))
    if math.abs(alpha) < 0.6 or T.leg >= 8 then
        AP.turnPending = false; AP.turn = nil
        setGameKeyState(0, 0); setGameKeyState(14, 0); setGameKeyState(16, 0)
        return false
    end
    if d2(cx, cy, T.sx, T.sy) >= 4.5 or os.clock() - T.t0 > 3.5 then
        T.dir = -T.dir; T.leg = T.leg + 1; T.sx, T.sy, T.t0 = cx, cy, os.clock()
    end
    local vx, vy = getCarSpeedVector(car)
    local sSpeed = (((vx or 0) * fx + (vy or 0) * fy) >= 0) and speed or -speed
    local sgn = (alpha > 0) and 1 or -1
    if T.dir == 1 then
        setGameKeyState(0, -sgn * 127)
        if sSpeed < 9 then setGameKeyState(16, 200); setGameKeyState(14, 0)
        else setGameKeyState(16, 0); setGameKeyState(14, 0) end
    else
        setGameKeyState(0, sgn * 127)
        if sSpeed > -9 then setGameKeyState(14, 255); setGameKeyState(16, 0)
        else setGameKeyState(14, 0); setGameKeyState(16, 0) end
    end
    return true
end

function AP_Tick()
    updateCarSize()
    if not AP.active then return end
    if not isCharInAnyCar(PLAYER_PED) then AP_Stop(true); return end
    local car = storeCarCharIsInNoSave(PLAYER_PED)
    if not car or not doesVehicleExist(car) then AP_Stop(true); return end
    local cx,cy,cz = getCarCoordinates(car)
    local heading = getCarHeading(car)
    local speed = getCarSpeed(car) * 3.6
    local now = os.clock()
    if FLY.on then
        FLY.tick()
        if AP._flyArrived then
            AP._flyArrived = false
            AP._waterArrived = true
            AP._pierArrived = true
        end
        return
    end
    if ap and (ap.on or AP.flyMode) then
        if not ap.on and AP.flyMode then
            ap.on = true
            if ap.mode == "idle" then ap.mode = "takeoff" end
        end
        runHeli()
        if AP._flyArrived then
            AP._flyArrived = false
            AP._waterArrived = true
            if ap.mode == "hover" or ap.mode == "idle" then
                AP.active = false
            end
        end
        return
    end

    local fx = AP.finalX or AP.tx; local fy = AP.finalY or AP.ty
    local chaining = AP.afterWaypointsTarget ~= nil and AP.waypoints ~= nil
        and (AP.routeMode == "reverse" or AP.routeMode == "forward")
    if not chaining and d2(cx, cy, fx, fy) < AP_CFG.ARRIVE_DIST then
        AP_Stop(true)
        return
    end

    if AP.waypoints then
        if AP.turnPending and AP_TurnAround(car, cx, cy, heading, speed) then return end
        if AP_FollowWaypoints(cx, cy, heading, speed) then return end
        AP.tx, AP.ty, AP.tz = AP.waypoints[1].x, AP.waypoints[1].y, AP.waypoints[1].z
    end

    AP_DriveToPoint(cx, cy, heading, speed, AP.tx, AP.ty)
end

local KEY = { THRUST_UP = 7, THRUST_DOWN = 5, ROLL = 0, PITCH = 1, YAW_POS = 16, YAW_NEG = 14, YAW_STICK = 3 }
local FLY = {
    arrive = 22.0,
    holdAlt = 8.0,
    maxAgl = 45.0,
    climbFree = 12.0,
    cruiseMin = 18.0,
    cruiseMax = 50.0,
    turnCapSpeed = 22.0,
    climbSpeed = 18.0,
    noseGain = 1.4,
    decel = 1.8,
    finalSpeed = 6.0,
    minSafeAgl = 6.0,
}
local CAL = { pitchSign = 1, rollSign = 1, yawSign = 1, yawScheme = 1, done = false }
pcall(function()
    local f = io.open(getWorkingDirectory() .. "/config/heli_autopilot.json", "r")
    if not f then return end
    local s = f:read("*a"); f:close()
    local ok, t = pcall(decodeJson, s)
    if ok and type(t) == "table" and type(t.cal) == "table" then
        for k, v in pairs(t.cal) do CAL[k] = v end
    end
end)

local heliUI = {
    takeoffAgl = 14.0,
    cruiseAgl = 22.0,
    speed = 170.0,
    arrive = 45.0,
    landAtTarget = false,
    terrain = false,
    clearance = 10.0,
    forceHeli = true,
    gThrust = 1.0,
    gCyclic = 1.0,
    gYaw = 1.0,
    maxNose = 30.0,
}

local function heli_say(t, c)
    msg(tostring(t))
end

local function wrap180(a)
    while a > 180 do a = a - 360 end
    while a < -180 do a = a + 360 end
    return a
end
local function deg(r) return r * 180 / math.pi end
local function rad(d) return d * math.pi / 180 end

local function attitude(car)
    local ok, res = pcall(function()
        local p = getCarPointer(car)
        if not p or p == 0 then return nil end
        local m = memory.getuint32(p + 0x14, false)
        if not m or m == 0 then return nil end
        local rx = memory.getfloat(m + 0x00, false)
        local ry = memory.getfloat(m + 0x04, false)
        local rz = memory.getfloat(m + 0x08, false)
        local ux = memory.getfloat(m + 0x10, false)
        local uy = memory.getfloat(m + 0x14, false)
        local uz = memory.getfloat(m + 0x18, false)
        local fx = memory.getfloat(m + 0x20, false)
        local fy = memory.getfloat(m + 0x24, false)
        local fz = memory.getfloat(m + 0x28, false)
        if not (finiteNumber(rx) and finiteNumber(ry) and finiteNumber(rz)
            and finiteNumber(ux) and finiteNumber(uy) and finiteNumber(uz)
            and finiteNumber(fx) and finiteNumber(fy) and finiteNumber(fz)) then
            return nil
        end
        return {
            heading = deg(math.atan2(-fx, fy)),
            pitch = deg(math.asin(clamp(fz, -1, 1))),
            roll = deg(math.atan2(-rz, uz)),
            _fromMatrix = true,
        }
    end)
    if ok and res then return res end
    local h = 0
    pcall(function() h = getCarHeading(car) end)
    return { heading = h, pitch = 0, roll = 0, _fromMatrix = false }
end

local function isHeli()
    if not isCharInAnyCar(PLAYER_PED) then return false end
    if heliUI.forceHeli then return true end
    return isCharInAnyHeli(PLAYER_PED)
end

ap = {
    on = false, mode = "idle", target = nil,
    route = nil, routeI = 1,
    baseZ = 0, holdHeading = 0, holdZ = 0,
    lastT = 0, lastX = 0, lastY = 0, lastZ = 0, lastPitch = 0, lastRoll = 0, lastHdg = 0,
    pitchRate = 0, rollRate = 0, yawRate = 0, vs = 0, vx = 0, vy = 0,
    iThrust = 0, pwm = 0, desPitchF = 0,
    landSince = 0, takeoffSince = 0, force = nil,
}
local T = { z = 0, agl = 0, speed = 0, pitch = 0, roll = 0, heading = 0, vs = 0, dist = nil, status = "выключен",
            thrust = 0, pitchC = 0, rollC = 0, yawC = 0 }

local function releaseKeys()
    for _, k in ipairs({ KEY.THRUST_UP, KEY.THRUST_DOWN, KEY.ROLL, KEY.PITCH, KEY.YAW_POS, KEY.YAW_NEG, KEY.YAW_STICK }) do
        setGameKeyState(k, 0)
    end
    pcall(setVirtualKeyDown, 0x57, false)
    pcall(setVirtualKeyDown, 0x53, false)
end

function AP_FlyStopKeys()
    releaseKeys()
end

stopAP = function(msgText)
    ap.on, ap.mode, ap.force = false, "idle", nil
    ap.route, ap.routeI = nil, 1
    releaseKeys()
    T.status = "выключен"
    AP.flyMode = false
    AP.active = false
    if msgText then heli_say(msgText) end
end

local function applyThrust(cmd)
    ap.pwm = ap.pwm + cmd
    local up, down = 0, 0
    if ap.pwm >= 1 then up = 255; ap.pwm = ap.pwm - 1
    elseif ap.pwm <= -1 then down = 255; ap.pwm = ap.pwm + 1 end
    ap.pwm = clamp(ap.pwm, -2, 2)
    setGameKeyState(KEY.THRUST_UP, up)
    setGameKeyState(KEY.THRUST_DOWN, down)
end

local function applyYaw(cmd, forced)
    local v = forced or math.floor(clamp(cmd * CAL.yawSign, -1, 1) * 255)
    if CAL.yawScheme == 1 then
        setGameKeyState(KEY.YAW_POS, v > 0 and v or 0)
        setGameKeyState(KEY.YAW_NEG, v < 0 and -v or 0)
        setGameKeyState(KEY.YAW_STICK, 0)
    else
        setGameKeyState(KEY.YAW_POS, 0); setGameKeyState(KEY.YAW_NEG, 0)
        setGameKeyState(KEY.YAW_STICK, clamp(math.floor(v / 2), -127, 127))
    end
end

local function applyCyclic(pitchCmd, rollCmd)
    local f = ap.force
    local pv = (f and f.pitch) or math.floor(clamp(pitchCmd * CAL.pitchSign, -1, 1) * 127)
    local rv = (f and f.roll) or math.floor(clamp(rollCmd * CAL.rollSign, -1, 1) * 127)
    setGameKeyState(KEY.PITCH, pv)
    setGameKeyState(KEY.ROLL, rv)
end

local function thrustControl(vsDes, dt, pitch)
    local err = vsDes - ap.vs
    ap.iThrust = clamp(ap.iThrust + err * dt * 0.15, -0.6, 0.6)
    local ff = clamp((1 / math.cos(rad(clamp(math.abs(pitch or 0), 0, 50))) - 1) * 0.5, 0, 0.25)
    return clamp((0.45 * err + ap.iThrust) * heliUI.gThrust + ff, -1, 1)
end

local function advanceRoute(x, y)
    if not ap.route or #ap.route < 1 then return end
    ap.routeI = ap.routeI or 1
    while ap.routeI < #ap.route do
        local wp = ap.route[ap.routeI]
        local d = math.sqrt((wp.x - x)^2 + (wp.y - y)^2)
        if d < ((ap.routeI < #ap.route) and 32 or heliUI.arrive) then
            ap.routeI = ap.routeI + 1
        else
            break
        end
    end
    local wp = ap.route[math.min(ap.routeI, #ap.route)]
    if wp then ap.target = { x = wp.x, y = wp.y, z = wp.z } end
end

local function heliLandStep(x, y, z, fwd, lat, inAir, now)
    local ok, gz = pcall(getGroundZFor3dCoord, x, y, z)
    local agl = (ok and type(gz) == "number" and gz > -50) and (z - gz) or (z - ap.baseZ)
    local vsDes = -clamp(agl * 0.25, 0.7, 3.5)
    local desPitch = clamp(fwd * 0.6, -6, 8)
    local desRoll = clamp(-lat * 0.5, -8, 8)
    if agl < 1.5 or not inAir then
        if ap.landSince == 0 then ap.landSince = now end
        vsDes = -2.0
        if now - ap.landSince > 1.5 then
            AP._flyArrived = true
            ap.mode = "idle"
            stopAP("[Вертолёт] Посадка завершена.")
            return nil
        end
    else
        ap.landSince = 0
    end
    return vsDes, desPitch, desRoll, ap.holdHeading
end

local function heliCruiseStep(x, y, z, a, fwd, lat, dist)
    local dx, dy = ap.target.x - x, ap.target.y - y
    local desHdg = deg(math.atan2(-dx, dy))
    local hdgErr = wrap180(desHdg - a.heading)
    local floorZ = ap.baseZ + heliUI.cruiseAgl
    local aimZ = ap.target and ap.target.z
    if not aimZ and ap.route and ap.route[ap.routeI] then
        aimZ = ap.route[ap.routeI].z
    end
    if aimZ then
        floorZ = math.max(floorZ, (aimZ or 0) + FLY.holdAlt)
    end
    local cruiseZ = math.min(floorZ, ap.baseZ + FLY.maxAgl)
    local dz = cruiseZ - z
    local vsDes = clamp(dz * 0.25, -2.2, 5.0)
    local lastPt = (not ap.route) or (ap.routeI >= #ap.route)
    local dfin = dist
    if ap.route and #ap.route > 0 then
        local lp = ap.route[#ap.route]
        dfin = math.sqrt((lp.x - x)^2 + (lp.y - y)^2)
    end

    local tSpeed = math.min(heliUI.speed / 3.6, FLY.cruiseMax)
    if math.abs(hdgErr) > 60 then
        tSpeed = math.min(tSpeed, FLY.turnCapSpeed)
    elseif math.abs(hdgErr) > 30 then
        tSpeed = math.min(tSpeed, (tSpeed + FLY.turnCapSpeed) * 0.55)
    end
    if dz > FLY.climbFree then tSpeed = math.min(tSpeed, FLY.climbSpeed) end
    tSpeed = math.max(FLY.cruiseMin, tSpeed)
    if dfin then
        local brake = math.sqrt(2 * FLY.decel * math.max(0, dfin - FLY.arrive))
        tSpeed = math.min(tSpeed, math.max(FLY.finalSpeed, brake))
    end
    local rawPitch = clamp(-(tSpeed - fwd) * FLY.noseGain, -heliUI.maxNose, 10)
    if dz > FLY.climbFree then rawPitch = math.min(rawPitch, -6) end
    local aglEst = z - (ap.baseZ or z)
    if aglEst < (FLY.minSafeAgl or 6) + 8 then
        local lim = lerp(-heliUI.maxNose, -4, clamp(1 - (aglEst - (FLY.minSafeAgl or 6)) / 10, 0, 1))
        if rawPitch < lim then rawPitch = lim end
    end
    ap.desPitchF = ap.desPitchF * 0.8 + rawPitch * 0.2
    local desRoll = clamp(-lat * 0.28, -9, 9)
    if dfin and dfin < (heliUI.arrive or FLY.arrive) and lastPt then
        ap.mode = heliUI.landAtTarget and "land" or "hover"
        ap.holdZ = z
        AP._flyArrived = true
        AP._waterArrived = true
        heli_say("[Вертолёт] Цель достигнута.")
    end
    return vsDes, ap.desPitchF, desRoll, desHdg
end

local function heliTakeoffStep(z, now)
    local routeZ = ap.target and ap.route and ap.route[1] and ap.route[1].z
    local targetZ = ap.baseZ + heliUI.takeoffAgl
    if routeZ and routeZ > ap.baseZ + 3 then
        targetZ = math.min(routeZ + 6, ap.baseZ + FLY.maxAgl)
    else
        targetZ = math.min(targetZ, ap.baseZ + FLY.maxAgl)
    end
    local rem = targetZ - z
    local vsDes = (rem > 2) and clamp(rem * 0.8, 2.0, 7.0) or clamp(rem * 0.4, -1.5, 1.5)
    if now - ap.takeoffSince > 12 and z - ap.baseZ < 0.5 then
        stopAP("[Вертолёт] Не поднимается 12 с. Проверьте двигатель и что вы за рулём.")
        return nil
    end
    if rem < 2.5 then
        ap.mode = ap.target and "cruise" or "hover"
        ap.holdZ = z
        heli_say(string.format("[Вертолёт] Взлёт готов (высота %.0f м)", z - ap.baseZ))
    end
    return vsDes, 0, 0, ap.holdHeading, rem
end

runHeli = function()
    if not isHeli() then stopAP("[Вертолёт] Вы покинули вертолёт, автопилот выключен."); return end
    local car = storeCarCharIsInNoSave(PLAYER_PED)
    local a = attitude(car)
    local x, y, z = getCarCoordinates(car)
    local now = os.clock()
    local dt = clamp(now - ap.lastT, 0.005, 0.1)
    if ap.lastT == 0 then dt = 0.016 end
    ap.lastT = now

    local function lp(old, new_, k) return old * (1 - k) + new_ * k end
    ap.vs = lp(ap.vs, (z - ap.lastZ) / dt, 0.25)
    ap.vx = lp(ap.vx, (x - ap.lastX) / dt, 0.25)
    ap.vy = lp(ap.vy, (y - ap.lastY) / dt, 0.25)
    ap.pitchRate = lp(ap.pitchRate, (a.pitch - ap.lastPitch) / dt, 0.3)
    ap.rollRate = lp(ap.rollRate, (a.roll - ap.lastRoll) / dt, 0.3)
    ap.yawRate = lp(ap.yawRate, wrap180(a.heading - ap.lastHdg) / dt, 0.3)
    ap.lastX, ap.lastY, ap.lastZ, ap.lastPitch, ap.lastRoll, ap.lastHdg = x, y, z, a.pitch, a.roll, a.heading

    local inAir = true
    pcall(function()
        if isCarInAirProperly then inAir = isCarInAirProperly(car)
        elseif isCarInAirProper then inAir = isCarInAirProper(car) end
    end)

    if inAir and ap.mode ~= "takeoff" and (math.abs(a.roll) > 60 or math.abs(a.pitch) > 60) then
        stopAP("[Вертолёт] Слишком большой наклон, автопилот выключен.")
        return
    end

    if ap.route then advanceRoute(x, y) end

    local fx, fy = -math.sin(rad(a.heading)), math.cos(rad(a.heading))
    local rx, ry = fy, -fx
    local fwd = ap.vx * fx + ap.vy * fy
    local lat = ap.vx * rx + ap.vy * ry
    local hs = math.sqrt(ap.vx * ap.vx + ap.vy * ap.vy)

    if ap.mode == "cruise" and not ap.target then ap.mode = "hover"; ap.holdZ = z end
    local dist = nil
    if ap.target then
        local dx, dy = ap.target.x - x, ap.target.y - y
        dist = math.sqrt(dx * dx + dy * dy)
    end

    local vsDes, desPitch, desRoll, desHdg = 0, 0, 0, ap.holdHeading
    local takeoffRem = nil
    if ap.mode == "takeoff" then
        vsDes, desPitch, desRoll, desHdg, takeoffRem = heliTakeoffStep(z, now)
        if not vsDes then return end
        local takeoffSpeed = 40.0 / 3.6
        desPitch = clamp(-(takeoffSpeed - fwd) * 0.45, -7, 2)
        desRoll = clamp(-lat * 0.35, -5, 5)
        desHdg = ap.holdHeading
    elseif ap.mode == "cruise" and ap.target then
        vsDes, desPitch, desRoll, desHdg = heliCruiseStep(x, y, z, a, fwd, lat, dist)
    elseif ap.mode == "hover" then
        vsDes = clamp((ap.holdZ - z) * 0.4, -2.5, 2.5)
        desPitch = clamp(fwd * 0.6, -6, 8)
        desRoll = clamp(-lat * 0.5, -8, 8)
        ap.desPitchF = desPitch
    elseif ap.mode == "land" then
        vsDes, desPitch, desRoll, desHdg = heliLandStep(x, y, z, fwd, lat, inAir, now)
        if not vsDes then return end
        ap.desPitchF = desPitch
    end

    local thrust = thrustControl(vsDes, dt, a.pitch)
    if ap.mode == "takeoff" and takeoffRem and takeoffRem > 6 then
        thrust = 1.0
        ap.iThrust = clamp(ap.iThrust, 0, 0.35)
    end
    local pitchCmd = clamp((0.03 * (desPitch - a.pitch) - 0.02 * ap.pitchRate) * heliUI.gCyclic, -1.0, 1.0)
    local rollCmd = clamp((0.03 * (desRoll - a.roll) - 0.02 * ap.rollRate) * heliUI.gCyclic, -0.7, 0.7)
    local yawRateDes = clamp(wrap180(desHdg - a.heading) * 0.8, -30, 30)
    local yawCmd = clamp(-(yawRateDes - ap.yawRate) * 0.03 * heliUI.gYaw, -0.8, 0.8)
    if ap.mode == "takeoff" then
        pitchCmd = clamp(pitchCmd, -0.5, 0.5)
        yawCmd = clamp(-(yawRateDes - ap.yawRate) * 0.018 * heliUI.gYaw, -0.35, 0.35)
    end

    local f = ap.force
    applyThrust(thrust)
    applyCyclic(pitchCmd, rollCmd)
    applyYaw(yawCmd, f and f.yaw)

    local base = ap.baseZ
    T.z, T.agl, T.speed, T.pitch, T.roll, T.heading, T.vs, T.dist = z, z - base, hs * 3.6, a.pitch, a.roll, a.heading, ap.vs, dist
    T.thrust, T.pitchC, T.rollC, T.yawC = thrust, pitchCmd, rollCmd, yawCmd
    local names = { takeoff = "взлёт", cruise = "лечу к цели", hover = "вишу", land = "сажусь" }
    T.status = names[ap.mode] or ap.mode
end

local function begin(mode)
    if not isHeli() then
        heli_say("[Вертолёт] Вы не в вертолёте. forceHeli=true для дирижабля.")
        return false
    end
    local car = storeCarCharIsInNoSave(PLAYER_PED)
    local a = attitude(car)
    if a._fromMatrix == false then
        heli_say("[Вертолёт] Матрица недоступна, лечу по курсу.")
    end
    local x, y, z = getCarCoordinates(car)
    local airborne = false
    pcall(function()
        if isCarInAirProperly then airborne = isCarInAirProperly(car)
        elseif isCarInAirProper then airborne = isCarInAirProper(car) end
    end)
    if mode == "land" and not airborne then
        heli_say("[Вертолёт] Вы уже на земле.")
        return false
    end
    ap.holdHeading, ap.holdZ = a.heading, z
    ap.lastT, ap.lastX, ap.lastY, ap.lastZ = os.clock(), x, y, z
    ap.lastPitch, ap.lastRoll, ap.lastHdg = a.pitch, a.roll, a.heading
    ap.pitchRate, ap.rollRate, ap.yawRate, ap.vs, ap.vx, ap.vy = 0, 0, 0, 0, 0, 0
    ap.iThrust, ap.pwm, ap.desPitchF, ap.landSince, ap.takeoffSince = 0, 0, 0, 0, os.clock()
    AP._flyArrived = false
    AP._waterArrived = false
    if not airborne then
        ap.baseZ = z
        pcall(switchCarEngine, car, true)
        ap.mode = "takeoff"
    else
        if ap.baseZ == 0 or z < ap.baseZ then ap.baseZ = z - 30 end
        ap.mode = mode or "cruise"
    end
    if mode == "land" and airborne then ap.mode = "land" end
    ap.on = true
    AP.flyMode = true
    AP.active = true
    heli_say("[Вертолёт] Автопилот включён (" .. tostring(ap.mode) .. ").")
    return true
end

function isFlyingVehicle()
    return isHeli()
end

function AP_DrawFlyRays() end

CYCLE = {
    generation = 0, enabled = false, water = false, state = "idle", rig = nil,
    barrelCount = 0, maxBarrels = 23,
    busy = false, menuRetries = 0, buyStatsCounted = false,
    carrying = false, loadRecoveries = 0,
    startTime = 0,
}

do
    local name = 'NEXAOIL_CARGO_' .. tostring(tonumber(k32.GetCurrentProcessId()))
    local stored = ffi.new('char[16]')
    local length = tonumber(k32.GetEnvironmentVariableA(name, stored, 16))
    if length > 0 and length < 16 then
        CYCLE.barrelCount = math.max(0, math.min(CYCLE.maxBarrels, math.floor(tonumber(ffi.string(stored, length)) or 0)))
    end

    function CYCLE.setBarrelCount(value)
        local count = math.max(0, math.min(CYCLE.maxBarrels, math.floor(tonumber(value) or 0)))
        if CYCLE.barrelCount ~= count then
            CYCLE.barrelCount = count
            k32.SetEnvironmentVariableA(name, tostring(count))
        end
        return count
    end
end


function headingTo(px, py, tx, ty)
    if getHeadingFromVector2d then return getHeadingFromVector2d(tx - px, ty - py) end
    return math.deg(math.atan2(tx - px, ty - py))
end


local STATE_LABELS = {
    idle = "Ожидает запуска",
    wait_vehicle = "Ждёт посадки в дирижабль",
    skip_empty = "Смена вышки (пусто)",
    to_rig = "Летит к вышке",
    to_sell = "Летит на продажу",
    stopping_rig = "Садится у вышки",
    wait_menu_rig = "Открывает меню вышки",
    exit_after_menu = "Ждёт высадки и возврата управления",
    sale_after_menu = "Ждёт отправления на пирс",
    walk_to_buy = "Идёт покупать бочку",
    wait_buy = "Ждёт покупки бочки",
    buy_wait_chat = "Ждёт подтверждения покупки",
    buy_confirmed = "Бочка куплена",
    walk_to_load = "Идёт к месту погрузки",
    wait_load = "Ждёт погрузки",
    load_wait_chat = "Ждёт подтверждения погрузки",
    load_confirmed = "Бочка загружена",
    enter_to_pier = "Садится в дирижабль",
    enter_to_next = "Садится в дирижабль",
    to_pier = "Летит к пирсу",
    stopping_pier = "Садится у пирса",
    wait_menu_pier = "Открывает меню пирса",
    wait_menu_sell_pier = "Меню: продажа на пирсе",
    walk_to_pier_pickup = "Идёт за бочкой на пирсе",
    wait_unload = "Ждёт разгрузки",
    unload_wait_chat = "Ждёт подтверждения разгрузки",
    walk_to_base = "Идёт продавать бочку",
    wait_sell = "Сдаёт бочку",
    sold = "Бочка продана",
    walk_back_pier = "Возвращается к дирижаблю",
    walk_back_buy = "Возвращается к вышке",
}
function stateToHuman(s) return STATE_LABELS[s] or tostring(s) end

local walkTo

function moveTo(x, y, z, timeout, arrivalRadius, stillNeeded, ignoreZ)
    do return walkTo(x, y, z, timeout or 25000, stillNeeded, arrivalRadius, ignoreZ)
    end
end

local AVOID_MARGIN = 0.85
function carBox(car)
    local okS, sz = pcall(getVehicleSize, car)
    if okS and sz and sz.halfW and sz.halfL then return -sz.halfW, sz.halfW, -sz.halfL, sz.halfL, true end
    if getModelDimensions then
        local okM, model = pcall(getCarModel, car)
        if okM and model then
            local ok, x0, y0, _, x1, y1 = pcall(getModelDimensions, model)
            if ok and x0 and x1 and y0 and y1 then return math.min(x0,x1), math.max(x0,x1), math.min(y0,y1), math.max(y0,y1), true end
        end
    end
    return -1.1, 1.1, -2.6, 2.6, false
end

function slab(p, d, lo, hi, tmin, tmax)
    if math.abs(d) < 1e-6 then
        if p < lo or p > hi then return nil end
        return tmin, tmax
    end
    local t1, t2 = (lo - p) / d, (hi - p) / d
    if t1 > t2 then t1, t2 = t2, t1 end
    tmin, tmax = math.max(tmin, t1), math.min(tmax, t2)
    if tmin > tmax then return nil end
    return tmin, tmax
end


local function loadApproachForOwnCar(car, pickup)
    return pickup.x, pickup.y, pickup.z, 0
end

walkTo = function(x, y, z, timeout, stillNeeded, arrivalRadius, ignoreZ)
    local owner = {}
    CYCLE.footTask = owner
    local generation = CYCLE.generation
    local deadline = os.clock() + (timeout or 25000) / 1000
    local loading = CYCLE.state == 'walk_to_buy' or CYCLE.state == 'walk_back_buy'
        or CYCLE.state == 'wait_buy' or CYCLE.state == 'walk_to_load'
        or CYCLE.state == 'walk_to_pier_pickup' or CYCLE.state == 'walk_back_pier'
        or CYCLE.state == 'wait_unload' or CYCLE.state == 'walk_to_base'
    local pace = loading and 6 or 4
    local radius = arrivalRadius or 1.3
    local waypoint, wx, wy, lastX, lastY, nextCheck, lastProgress, nextJump
    local issued = false
    local function release()
        setGameKeyState(0, 0); setGameKeyState(1, 0); setGameKeyState(16, 0)
    end
    local function finish(reached)
        if CYCLE.footTask == owner then
            CYCLE.footTask = nil
            CYCLE.footDist = nil
            release()
            setGameKeyState(21, 0)
        end
        return reached
    end
    local nextJump
    while CYCLE.footTask == owner and currentDrive(generation) and os.clock() < deadline do
        if isCharInAnyCar(PLAYER_PED) or (stillNeeded and not stillNeeded()) then return finish(false) end
        while OWN.isFrozen() and CYCLE.footTask == owner do
            release()
            deadline = deadline + 0.1
            wait(100)
        end
        local px, py, pz = getCharCoordinates(PLAYER_PED)
        local canUseFoundationJump = not CYCLE.carrying and CYCLE.state ~= 'walk_to_load'
        local onLowFoundation = canUseFoundationJump and nearRigFoundation(px, py, pz)
        local dist = d2(px, py, x, y)
        CYCLE.footDist = dist
        if dist <= radius and not (onLowFoundation and (z - pz) > 0.35) and (ignoreZ or pz >= z - 1.2) then
            CYCLE.footDist = nil
            return finish(true)
        end
        local camX, camY = getActiveCameraCoordinates()
        local atX, atY = getActiveCameraPointAt()
        local fx, fy = atX - camX, atY - camY
        local flen = math.sqrt(fx*fx + fy*fy)
        if flen > 0.001 and dist > 0.05 then
            fx, fy = fx / flen, fy / flen
            local dx, dy = (x - px) / dist, (y - py) / dist
            local power = dist > 1.5 and 255 or 110
            setGameKeyState(0, math.floor((dx*fy - dy*fx) * power))
            setGameKeyState(1, math.floor(-(dx*fx + dy*fy) * power))
            setGameKeyState(16, (pace >= 6 and dist > 8) and 255 or 0)
        end
        local now = os.clock()
        if canUseFoundationJump and (not nextJump or now >= nextJump)
            and needsPlatformJump(px, py, pz, x, y, z) and (dist < 3.8 or onLowFoundation) then
            taskJump(PLAYER_PED, true)
            nextJump = now + 2.0
        end
        wait(0)
    end
    return finish(false)
end



function pressAlt()
    setGameKeyState(1, 0); setGameKeyState(0, 0); setGameKeyState(21, 0)
    wait(40)
end

local function standoffPoint(px, py, tx, ty, dist)
    local dx, dy = tx - px, ty - py
    local d = math.sqrt(dx * dx + dy * dy)
    if d <= dist or d < 0.001 then return tx, ty end
    return tx - dx / d * dist, ty - dy / d * dist
end

function CYCLE.buyLegit(pickup, generation, rig, attempt)
    attempt = attempt or 1
    local function active()
        return CYCLE.enabled and CYCLE.generation == generation and CYCLE.rig == rig
    end
    local function walking()
        return CYCLE.state == "walk_to_buy" or CYCLE.state == "walk_back_buy"
    end
    local walkState = CYCLE.state
    local targetZ = pickup.z or 0
    if not active() then return false end
    if CYCLE.state == "buy_confirmed" then return true end
    local ax, ay = getCharCoordinates(PLAYER_PED)
    if d2(ax, ay, pickup.x, pickup.y) > 12 then
        local sx, sy = standoffPoint(ax, ay, pickup.x, pickup.y, 10)
        msg(string.format('Безопасный подход к покупке (~10 м), попытка %d/3', attempt))
        moveTo(sx, sy, targetZ, 15000, 1.0,
            function() return active() and walking() end)
        wait(700)
    end
    for _ = 1, 2 do
        if not active() or not walking() then break end
        local reached = moveTo(pickup.x, pickup.y, targetZ, 12000, 0.5,
            function() return active() and walking() end)
        if reached or not walking() then break end
        wait(200)
    end
    if not active() then return false end
    if CYCLE.state == "buy_confirmed" then return true end
    local live = getClosestPickup({3632}, pickup.x, pickup.y, pickup.z or 0, 4.0)
    if not live and walking() then
        setGameKeyState(16, 0)
        live = waitClosestPickup({3632}, pickup.x, pickup.y, pickup.z or 0, 6.0, 10000)
        setGameKeyState(16, 0)
    end
    if live then
        pickup = live
        targetZ = live.z or 0
        rig.buyPickup = {x=live.x, y=live.y, z=live.z, id=live.id}
        local px, py = getCharCoordinates(PLAYER_PED)
        if walking() and d2(px, py, live.x, live.y) > 0.7 then
            moveTo(live.x, live.y, targetZ, 6000, 0.5,
                function() return active() and walking() end)
        end
    elseif walking() then
        CYCLE_Stop('{FF634F}Живого пикапа покупки (3632) не найдено')
        return false
    end
    if walking() then
        local px, py, pz = getCharCoordinates(PLAYER_PED)
        if pz - targetZ > 1.0 then
            print(string.format('[NexaOilBot] спуск к пикапу: pz=%.2f pickupZ=%.2f', pz, targetZ))
            local dx, dy = pickup.x - px, pickup.y - py
            local dd = math.sqrt(dx * dx + dy * dy)
            local ex, ey = pickup.x, pickup.y
            if dd > 0.01 then ex = pickup.x + dx / dd * 2.5; ey = pickup.y + dy / dd * 2.5 end
            moveTo(ex, ey, targetZ, 8000, 0.8,
                function() return active() and walking() end)
            wait(400)
            moveTo(pickup.x, pickup.y, targetZ, 8000, 0.5,
                function() return active() and walking() end)
        end
    end
    if walking() then
        local px, py = getCharCoordinates(PLAYER_PED)
        if d2(px, py, pickup.x, pickup.y) > 0.75 then
            CYCLE_Stop('Не дошёл до пикапа покупки')
            return false
        end
        CYCLE.state = "wait_buy"
        CYCLE.buyStatsCounted = false
        if pickup.id then pcall(sampSendPickedUpPickup, pickup.id) end
    end
    if CYCLE.state ~= "wait_buy" and CYCLE.state ~= "buy_wait_chat" then return false end
    print(string.format('[NexaOilBot] ожидание покупки: пикап id=%s @ %.1f, %.1f (попытка %d/3)',
        tostring(pickup.id), pickup.x, pickup.y, attempt))
    local deadline = os.clock() + 12
    local nextPress = 0
    local nextNotify = 0
    while active() and (CYCLE.state == "wait_buy" or CYCLE.state == "buy_wait_chat")
        and os.clock() < deadline do
        local now = os.clock()
        if now >= nextNotify then
            if pickup.id then pcall(sampSendPickedUpPickup, pickup.id) end
            nextNotify = now + 0.5
        end
        if CYCLE.state == "wait_buy" and now >= nextPress then
            local px, py = getCharCoordinates(PLAYER_PED)
            local liveNow = getClosestPickup({3632}, px, py, targetZ, 3.0)
            if liveNow then
                pickup = liveNow
                targetZ = liveNow.z or targetZ
                rig.buyPickup = {x=liveNow.x, y=liveNow.y, z=liveNow.z, id=liveNow.id}
            end
            setGameKeyState(16, 0)
            moveTo(pickup.x, pickup.y, targetZ, 400, 0.3,
                function() return active() and CYCLE.state == "wait_buy" end)
            nextPress = os.clock() + 0.3
        else
            wait(100)
        end
    end
    if active() and (CYCLE.state == "wait_buy" or CYCLE.state == "buy_wait_chat") then
        if attempt < 3 then
            msg(string.format('Покупка не подтверждена, отхожу на ~10 м и повторяю (%d/3)', attempt))
            CYCLE.state = walkState
            if type(sampIsDialogActive) == 'function' and sampIsDialogActive() then
                pcall(sampCloseCurrentDialogWithButton, 0)
                wait(300)
            end
            local rx, ry = getCharCoordinates(PLAYER_PED)
            local sx, sy = standoffPoint(rx, ry, pickup.x, pickup.y, 10)
            setGameKeyState(16, 0)
            moveTo(sx, sy, targetZ, 10000, 1.0,
                function() return active() and walking() end)
            wait(1000)
            return CYCLE.buyLegit(pickup, generation, rig, attempt + 1)
        end
        CYCLE_Stop('Покупка не подтверждена после 3 попыток')
        return false
    end
    return active()
end

function CYCLE.confirmPurchase(source, amount)
    if not CYCLE.enabled then return false end
    local st = CYCLE.state
    if st ~= "wait_buy" and st ~= "buy_wait_chat" then return false end
    local cost = 0
    if type(amount) == 'number' then
        if amount < 0 then cost = -amount end
    else
        cost = tonumber(intStats.lastBuyPrice) or 0
    end
    if cost > 0 and not CYCLE.buyStatsCounted then
        statsAddMoneySpent(cost, true)
        CYCLE.buyStatsCounted = true
    end
    intStats.lastBuyPrice = 0
    boolStats.objectcheck = true
    CYCLE.carrying = true
    CYCLE.busy = false
    CYCLE.state = 'buy_confirmed'
    if cost > 0 then
        msg(string.format('{32CD32}Купил бочку (-$%s) [%s] -> к погрузке', tostring(cost), tostring(source)))
    else
        msg(string.format('{32CD32}Бочка подтверждена [%s] -> к погрузке', tostring(source)))
    end
    local generation, rig = CYCLE.generation, CYCLE.rig
    Tasks.start(function()
        wait(150)
        if CYCLE.enabled and CYCLE.generation == generation and CYCLE.rig == rig
            and CYCLE.state == 'buy_confirmed' and CYCLE.carrying then
            CYCLE_AfterBuy()
        end
    end)
    return true
end

local vehicleMenuKey = require('game.keys').vehicle.TOGGLESUBMISSION
local menuKeyPress

local function releaseMenuKey()
    if menuKeyPress then
        menuKeyPress = nil
        setGameKeyState(vehicleMenuKey, 0)
    end
end

function pressTwo(expectedState, generation)
    if menuKeyPress or not currentDrive(generation) or CYCLE.state ~= expectedState
        or sampIsChatInputActive() or sampIsDialogActive() or not isCharInAnyCar(PLAYER_PED) then
        return false
    end
    local car = storeCarCharIsInNoSave(PLAYER_PED)
    if not doesVehicleExist(car) or getDriverOfCar(car) ~= PLAYER_PED then return false end

    local press = {}
    menuKeyPress = press
    local deadline = os.clock() + 0.18
    repeat
        setGameKeyState(vehicleMenuKey, 255)
        wait(0)
    until menuKeyPress ~= press or os.clock() >= deadline or not currentDrive(generation)
        or CYCLE.state ~= expectedState or sampIsChatInputActive() or sampIsDialogActive()
        or not doesVehicleExist(car) or getDriverOfCar(car) ~= PLAYER_PED
    if menuKeyPress == press then releaseMenuKey() end
    return true
end

function waitFullStop(timeoutMs)
    local generation, state = CYCLE.generation, CYCLE.state
    timeoutMs = timeoutMs or 8000
    local t0 = os.clock()
    setGameKeyState(16, 0); setGameKeyState(0, 0)
    while os.clock() - t0 < (timeoutMs / 1000) do
        if not currentDrive(generation) or CYCLE.state ~= state then return false end
        if not isCharInAnyCar(PLAYER_PED) then
            setGameKeyState(14, 0); setGameKeyState(16, 0); return true
        end
        local car = storeCarCharIsInNoSave(PLAYER_PED)
        local spd = 999
        if car and doesVehicleExist(car) then
            local ok, s = pcall(getCarSpeed, car)
            if ok and s then spd = s * 3.6 end
        end
        if spd < 2.0 then
            setGameKeyState(14, 0); setGameKeyState(16, 0)
            if car and doesVehicleExist(car) then
                pcall(setCarForwardSpeed, car, 0.0)
            end
            wait(250)
            return true
        end
        if spd > 6 then
            setGameKeyState(14, 255); setGameKeyState(16, 0)
        else
            setGameKeyState(14, 0); setGameKeyState(16, 0)
            if car and doesVehicleExist(car) then
                pcall(setCarForwardSpeed, car, 0.0)
            end
        end
        wait(50)
    end
    if not currentDrive(generation) or CYCLE.state ~= state then return false end
    setGameKeyState(14, 0); setGameKeyState(16, 0)
    if isCharInAnyCar(PLAYER_PED) then
        local car = storeCarCharIsInNoSave(PLAYER_PED)
        if car then pcall(setCarForwardSpeed, car, 0.0) end
    end
    return false
end

function hardStopVehicle()
    setGameKeyState(16, 0)
    setGameKeyState(0, 0)
    setGameKeyState(14, 0)
    if isCharInAnyCar(PLAYER_PED) then
        local car = storeCarCharIsInNoSave(PLAYER_PED)
        if car and doesVehicleExist(car) then
            pcall(setCarForwardSpeed, car, 0.0)
        end
    end
end

function findDialogLine(text, needle)
    if not text or not needle then return nil end
    local needles = type(needle) == "table" and needle or {needle}
    local idx = 0
    for line in text:gmatch('([^\n\r]+)') do
        local cl = stripColors(line)
        for _, n in ipairs(needles) do if n and n ~= "" and cl:find(n, 1, true) then return idx end end
        idx = idx + 1
    end
    return nil
end

function findDialogLineAny(text, parts)
    local idx = 0
    for line in text:gmatch('([^\n\r]+)') do
        local cl = stripColors(line)
        for _, p in ipairs(parts) do if p and cl:find(p, 1, true) then return idx, cl end end
        idx = idx + 1
    end
    return nil
end

function findLoadSlotIndex(text)
    if not text or text == '' then return 0 end
    local lines, slot1Occupied, slot2Index, freeIndex = {}, false, nil, nil
    local occupiedWords = {'занят', 'занята', 'занято', 'загружен', 'загружена', 'установлен', 'установлена', 'заполнен', 'заполнена'}
    local freeWords = {'свобод', 'пуст', 'доступен', 'доступна'}

    for line in text:gmatch('([^\n\r]+)') do
        local cl = stripColors(line):lower()
        local idx = #lines
        lines[#lines + 1] = cl
        local mentions1 = cl:find('слот 1', 1, true) or cl:find('слот №1', 1, true)
            or cl:find('слот #1', 1, true) or cl:find('1-й слот', 1, true)
            or cl:find('первый слот', 1, true)
        local mentions2 = cl:find('слот 2', 1, true) or cl:find('слот №2', 1, true)
            or cl:find('слот #2', 1, true) or cl:find('2-й слот', 1, true)
            or cl:find('второй слот', 1, true)
        if mentions1 then
            for _, w in ipairs(occupiedWords) do
                if cl:find(w, 1, true) then slot1Occupied = true; break end
            end
        end
        if mentions2 then slot2Index = idx end
        for _, w in ipairs(freeWords) do
            if cl:find(w, 1, true) then freeIndex = idx; break end
        end
    end

    if slot1Occupied and slot2Index ~= nil then return slot2Index end
    if freeIndex ~= nil then return freeIndex end
    return 0
end

function CYCLE.beginSession()
    if not CYCLE.enabled or not CYCLE.startTime or CYCLE.startTime <= 0 then
        CYCLE.startTime = os.time()
    end
    CYCLE.enabled = true
end

function CYCLE.ensureEngine(generation)
    if not currentDrive(generation) or not isCharInAnyCar(PLAYER_PED) then return false end
    local car = storeCarCharIsInNoSave(PLAYER_PED)
    if not car or not doesVehicleExist(car) or getDriverOfCar(car) ~= PLAYER_PED then return false end
    if OWN.car and doesVehicleExist(OWN.car) and OWN.car ~= car then return false end
    local ok, running = pcall(isCarEngineOn, car)
    if not ok then return false end
    if running then return true end
    sampSendChat('/engine')
    for _ = 1, 15 do
        wait(200)
        if not currentDrive(generation) or not isCharInAnyCar(PLAYER_PED)
            or storeCarCharIsInNoSave(PLAYER_PED) ~= car then return false end
        local checked, started = pcall(isCarEngineOn, car)
        if checked and started then return true end
    end
    return false
end

function CYCLE_Stop(reason)
    OWN.menuExit, OWN.expectedVehicleExit, OWN.vehicleExitEventAt = nil, false, 0
    for _, k in ipairs({0, 1, 14, 16, 21}) do pcall(setGameKeyState, k, 0) end
    CYCLE.generation = CYCLE.generation + 1
    releaseMenuKey()
    windowKeys.release()
    clearDoorTask()
    local was = CYCLE.state
    local wasBarrels = CYCLE.barrelCount
    local wasRig = CYCLE.rig and CYCLE.rig.bizNumber or 0
    if wasBarrels > 0 or (was ~= "idle" and wasRig > 0) then
        ini.set.lastRig = wasRig
        ini.set.lastState = was
        saveIni()
    end
    CYCLE.enabled = false; CYCLE.state = "idle"; CYCLE.busy = false
    CYCLE.rig = nil; CYCLE.startTime = 0
    CYCLE.water = false; CYCLE.carrying = false; CYCLE.loadRecoveries = 0
    AP_Stop(true)
    if reason then msg(reason) end
    if wasBarrels > 0 or wasRig > 0 then
        msg(string.format('{FFD700}Стоп на этапе "%s": бочек %d, вышка #%d',
            stateToHuman(was), wasBarrels, wasRig))
    end
end

function prepareDrive()
    for _, k in ipairs({0, 1, 14, 16, 21}) do
        pcall(setGameKeyState, k, 0)
    end
    if isCharInAnyCar(PLAYER_PED) then
        local car = storeCarCharIsInNoSave(PLAYER_PED)
        if car and doesVehicleExist(car) then
            pcall(freezeCarPosition, car, false)
        end
    end
end

function nearestPierEntry(x, y)
    if PIER_ROUTE and #PIER_ROUTE >= 1 then
        local i = nearestRouteIndex(PIER_ROUTE, x, y)
        local p = PIER_ROUTE[i]
        if p then return p.x, p.y, p.z or PIER_COORDS.z, i end
    end
    return PIER_COORDS.x, PIER_COORDS.y, PIER_COORDS.z, nil
end

function CYCLE_GoPier()
    CYCLE.busy = false; CYCLE.menuRetries = 0
    CYCLE.state = "to_pier"
    AP.active = false
    AP.waypoints = nil; AP.wpIndex = 1; AP.wpLocked = false
    AP.turnPending = false; AP.turn = nil; AP.afterWaypointsTarget = nil
    AP.routeMode = "direct"
    AP._chainPierRoute = false
    local rig = CYCLE.rig
    if not (rig and RIG_ROUTES and RIG_ROUTES[rig.bizNumber] and #RIG_ROUTES[rig.bizNumber] >= 2) then
        rig = AP_FindNearestWaterRig(0, false)
    end
    if rig and RIG_ROUTES and RIG_ROUTES[rig.bizNumber] and #RIG_ROUTES[rig.bizNumber] >= 2 then
        CYCLE.rig = rig
        local route = RIG_ROUTES[rig.bizNumber]
        local pier = route[1]
        AP_LeaveRig(rig, pier.x, pier.y, pier.z or PIER_COORDS.z, false)
    else
        AP_GoToPier(true)
    end
    msg(string.format('Бочек %d/%d -> летим на пирс (обратный route)', CYCLE.barrelCount, CYCLE.maxBarrels))
end

function CYCLE_SkipEmptyRig()
    if not CYCLE.enabled then return end
    local generation = CYCLE.generation
    local now = os.clock()
    if CYCLE._skipAt and (now - CYCLE._skipAt) < 8 then return end
    CYCLE._skipAt = now

    local rig = CYCLE.rig
    local skipped = rig and rig.bizNumber or 0
    if rig then
        rig.liters = 0
        rig._emptyUntil = now + 180
    end
    CYCLE.state = 'skip_empty'
    CYCLE.busy = true
    pcall(AP_Stop, true)
    pcall(prepareDrive)
    for _, k in ipairs({0, 1, 14, 16, 21}) do pcall(setGameKeyState, k, 0) end
    wait(400)
    if not currentDrive(generation) then return end

    if not isCharInAnyCar(PLAYER_PED) then
        msg('Сажусь в дирижабль (без ТП)...')
        local car = findOwnCar()
        if car then unlockOwnCar(car) end
        wait(300)
        if not currentDrive(generation) then return end
        AP_EnterCar()
        wait(500)
        if not currentDrive(generation) then return end
    end

    if not CYCLE.enabled then return end
    if not isCharInAnyCar(PLAYER_PED) then
        CYCLE.busy = false
        CYCLE.state = 'wait_vehicle'
        msg('{FF634F}Машина закрыта/не сел — открой вручную (L / /lock), цикл продолжит')
        return
    end
    if not CYCLE.ensureEngine(generation) then
        CYCLE_Stop('Не удалось запустить двигатель после пустой вышки')
        return
    end
    CYCLE.busy = false

    if skipped > 0 then
        msg(string.format('{FFD700}Вышка #%d пустая -> другая', skipped))
    end
    wait(500)
    if not currentDrive(generation) then return end
    CYCLE.water = false
    CYCLE.rig = nil
    CYCLE_NextRig()
end

function CYCLE_NextRig()
    if not isCharInAnyCar(PLAYER_PED) then
        msg('{FF634F}Сядь в дирижабль (модель 9200)')
        CYCLE.enabled = false; return
    end
    do
        local car = storeCarCharIsInNoSave(PLAYER_PED)
        local ok, model = pcall(getCarModel, car)
        if not (ok and model == 9200) then
            msg('{FF634F}Нужен дирижабль модели 9200')
            CYCLE.enabled = false; return
        end
        OWN.car = car
    end
    prepareDrive()
    if not CYCLE.startTime or CYCLE.startTime == 0 then
        CYCLE.startTime = os.time()
    end
    if CYCLE.barrelCount >= CYCLE.maxBarrels then CYCLE_GoPier(); return end

    local rig = AP_FindNearestWaterRig(10, true)
    if not rig then
        rig = AP_FindNearestWaterRig(0, false)
    end
    if not rig then msg('{FF634F}Нет подходящих вышек'); CYCLE.enabled = false; return end
    CYCLE.rig = rig; CYCLE.busy = false; CYCLE.menuRetries = 0
    CYCLE.state = "to_rig"
    AP.active = false
    AP_GoToRig(rig, true)
    local oilStr = rig.liters and string.format(" [%d/%d]", rig.liters, rig.max) or ""
    local hasRec = (RIG_ROUTES and RIG_ROUTES[rig.bizNumber]) and " +запись" or ""
    local modeStr = " [LEGIT]"
    msg(string.format('Цикл -> вышка #%d%s%s%s (бочек: %d/%d)',
        rig.bizNumber, oilStr, hasRec, modeStr, CYCLE.barrelCount, CYCLE.maxBarrels or 23))
end

function CYCLE_OnArriveRig()
    if CYCLE.busy then return end
    local generation = CYCLE.generation
    CYCLE.busy = true; CYCLE.state = "stopping_rig"
    CYCLE.menuRetries = tonumber(CYCLE.menuRetries) or 0
    msg('Вышка: остановка...')
    Tasks.start(function()
        local ok, err = pcall(function()
            AP_Stop(true)
            wait(50)
            if not currentDrive(generation) or CYCLE.state ~= "stopping_rig" then return end
            hardStopVehicle()
            wait(100)
            if not currentDrive(generation) or CYCLE.state ~= "stopping_rig" then return end
            if not isCharInAnyCar(PLAYER_PED) then
                msg('{FF634F}Нужно быть в дирижабле'); CYCLE.busy = false; CYCLE_Stop(); return
            end
            local currentCar = storeCarCharIsInNoSave(PLAYER_PED)
            if currentCar and doesVehicleExist(currentCar) then OWN.car = currentCar end
            waitFullStop(4000)
            wait(200)
            if not currentDrive(generation) or CYCLE.state ~= "stopping_rig" then return end
            hardStopVehicle()
            CYCLE.state = "wait_menu_rig"
            msg('Вышка: меню "2"'); pressTwo("wait_menu_rig", generation); wait(1400)
            if CYCLE.state == "wait_menu_rig" and not sampIsDialogActive() then
                wait(200); pressTwo("wait_menu_rig", generation); wait(1000)
            end
        end)
        if not ok then
            print('[NexaOilBot] OnArriveRig: ' .. tostring(err))
            msg('{FF634F}Сбой парковки, пробую меню...')
            pcall(function()
                setGameKeyState(14, 0); setGameKeyState(16, 0); setGameKeyState(0, 0)
            end)
        end
        if not currentDrive(generation) then return end
        if CYCLE.state ~= "wait_menu_rig" and CYCLE.state ~= "stopping_rig" then return end
        CYCLE.busy = false
        if CYCLE.state == "wait_menu_rig" and not sampIsDialogActive() then
            CYCLE.menuRetries = CYCLE.menuRetries + 1
            if CYCLE.menuRetries < 3 then
                wait(400)
                if currentDrive(generation) and CYCLE.state == "wait_menu_rig" then CYCLE_OnArriveRig() end
            else
                CYCLE_Stop('{FF634F}Не удалось открыть меню')
            end
        end
    end)
end

function CYCLE.runBarrelStep(run)
    return Tasks.start(run)
end

function CYCLE_AfterMenuRig()
    local rig = CYCLE.rig
    if not rig then CYCLE_Stop('{FF634F}Нет вышки'); return end
    local tableRig = nil
    for _, r in ipairs(WATER_RIGS) do if r.bizNumber == rig.bizNumber then tableRig = r; break end end
    local bp = (tableRig and tableRig.buyPickup) or rig.buyPickup or rig
    if not bp or not bp.x then CYCLE_Stop('{FF634F}Нет координат покупки #' .. tostring(rig.bizNumber)); return end
    local generation = CYCLE.generation
    CYCLE.state = "walk_to_buy"; CYCLE.busy = true
    CYCLE.runBarrelStep(function()
        if not currentDrive(generation) or CYCLE.rig ~= rig or CYCLE.state ~= 'walk_to_buy' then return end
        if isCharInAnyCar(PLAYER_PED) then
            if not AP_ExitCar() then
                CYCLE_Stop('Не удалось выйти из дирижабля перед покупкой')
                return
            end
            wait(300)
        end
        if not OWN.readyOnFoot() then CYCLE_Stop("Высадка: управление изменилось перед покупкой"); return end
        if CYCLE.carrying then
            CYCLE.busy = false
            CYCLE_AfterBuy()
            return
        end
        local px, py, pz = getCharCoordinates(PLAYER_PED)
        do
            local buyPickup = findPickupQuick({3632}, bp.x, bp.y, bp.z or 0, 12.0)
            local target = buyPickup or {x=bp.x, y=bp.y, z=bp.z or 0, id=bp.id}
            rig.buyPickup = {x=target.x, y=target.y, z=target.z, id=target.id}
            msg(string.format('К покупке #%d [walk]: %.1f, %.1f', rig.bizNumber, target.x, target.y))
            CYCLE.buyLegit(target, generation, rig)
        end
        if CYCLE.state == 'walk_to_buy' or CYCLE.state == 'wait_buy'
            or CYCLE.state == 'buy_wait_chat' then CYCLE.busy = false end
    end)
end

function CYCLE.findVehicleLoadPickup(rig, maxDist, prefer19300, only19300)
    if not rig or isCharInAnyCar(PLAYER_PED) then return nil end
    local car = findOwnCar()
    if not car or not doesVehicleExist(car) or OWN.car ~= car then return nil end
    maxDist = maxDist or 8
    local cx, cy, cz = getCarCoordinates(car)
    local buy = rig.buyPickup
    local exclude = buy and buy.id
    local pickup
    if only19300 then
        pickup = getClosestPickup({19300}, cx, cy, cz, maxDist)
    elseif prefer19300 then
        pickup = getClosestPickup({19300}, cx, cy, cz, maxDist, exclude)
            or getClosestPickup({1559}, cx, cy, cz, maxDist, exclude)
    else
        pickup = getClosestPickup({19300, 1559}, cx, cy, cz, maxDist, exclude)
    end
    if not pickup or type(pickup.id) ~= 'number' or not pickup.handle then return nil end
    local handle = sampGetPickupHandleBySampId(pickup.id)
    if not handle or handle == 0 or handle ~= pickup.handle or not doesPickupExist(handle) then return nil end
    local x, y, z = getPickupCoordinates(handle)
    if getDistanceBetweenCoords3d(cx, cy, cz, x, y, z) >= maxDist then return nil end
    return {id = pickup.id, handle = handle, x = x, y = y, z = z}
end

function CYCLE.loadPickupValid(pickup)
    if not pickup or type(pickup.id) ~= 'number' or not pickup.handle then return false end
    local ok, handle = pcall(sampGetPickupHandleBySampId, pickup.id)
    return ok and handle == pickup.handle and doesPickupExist(handle)
end

function CYCLE.reopenLoadMenu(generation, rig)
    local function pending()
        return CYCLE.enabled and CYCLE.generation == generation and CYCLE.rig == rig
            and CYCLE.carrying and (CYCLE.state == 'walk_to_load' or CYCLE.state == 'wait_load')
    end
    if not pending() then return end
    CYCLE.loadRecoveries = (CYCLE.loadRecoveries or 0) + 1
    if CYCLE.loadRecoveries > 2 then
        CYCLE_Stop('Маркер погрузки пропал после повторных попыток')
        return
    end
    msg('Маркер погрузки пропал. Возвращаюсь в дирижабль и открываю меню заново')
    wait(500)
    if not pending() then return end
    local entered = AP_EnterCar()
    if not pending() then return end
    if not entered or not isCharInAnyCar(PLAYER_PED) then
        CYCLE_Stop('Не удалось сесть в транспорт для повторного запуска погрузки')
        return
    end
    CYCLE.busy = false
    CYCLE_OnArriveRig()
end

function CYCLE_AfterBuy()
    local rig = CYCLE.rig
    if not rig then CYCLE_Stop('{FF634F}Нет вышки'); return end
    CYCLE.state = "walk_to_load"; CYCLE.busy = true
    local generation = CYCLE.generation
    CYCLE.runBarrelStep(function()
        wait(200)
        if not CYCLE.enabled or CYCLE.generation ~= generation or CYCLE.rig ~= rig then return end
        local px, py, pz = getCharCoordinates(PLAYER_PED)
        
        local putPickup
        local findDeadline = os.clock() + 3
        while CYCLE.enabled and CYCLE.generation == generation and CYCLE.rig == rig
            and os.clock() < findDeadline do
            putPickup = CYCLE.findVehicleLoadPickup(rig, 10, true)
            if putPickup then break end
            wait(150)
        end
        if not CYCLE.enabled or CYCLE.generation ~= generation or CYCLE.rig ~= rig then return end
        if not putPickup then CYCLE.reopenLoadMenu(generation, rig); return end
        local car = findOwnCar()
        if not car then CYCLE_Stop('Не найден свой транспорт для погрузки'); return end
        local startX, startY = getCarCoordinates(car)
        local ax, ay, az, markerDist = loadApproachForOwnCar(car, putPickup)
        rig.loadPickup = {x=putPickup.x, y=putPickup.y, z=putPickup.z, id=putPickup.id}
        msg(string.format('Погрузка @ %.1f, %.1f | подход %.1f м от пикапа',
            putPickup.x, putPickup.y, markerDist or 0))
        local lastCheck, markerMisses, markerOK = 0, 0, true
        local function markerStable()
            if not CYCLE.enabled or CYCLE.generation ~= generation or CYCLE.rig ~= rig then return false end
            local now = os.clock()
            if now - lastCheck < 0.25 then return markerOK end
            lastCheck = now
            if not doesVehicleExist(car) then markerOK = false; return false end
            local cx, cy = getCarCoordinates(car)
            if d2(cx, cy, startX, startY) > 1.2 then markerOK = false; return false end
            if CYCLE.loadPickupValid(putPickup) then markerMisses = 0
            else markerMisses = markerMisses + 1 end
            markerOK = markerMisses < 2
            return markerOK
        end
        local ok = moveTo(ax, ay, az or pz or 0, 25000, 0.5,
            function() return CYCLE.state == 'walk_to_load' and markerStable() end, true)
        if CYCLE.state == 'load_confirmed' then return end
        if not ok or not markerStable() then CYCLE.reopenLoadMenu(generation, rig); return end
        if CYCLE.state == 'walk_to_load' then CYCLE.state = 'wait_load' end
        local deadline = os.clock() + 12
        while CYCLE.enabled and CYCLE.generation == generation and CYCLE.rig == rig
            and (CYCLE.state == 'wait_load' or CYCLE.state == 'load_wait_chat')
            and os.clock() < deadline do
            if not markerStable() then CYCLE.reopenLoadMenu(generation, rig); return end
            local dialogOpen = type(sampIsDialogActive) == 'function' and sampIsDialogActive()
            if not dialogOpen and putPickup.id and type(sampSendPickedUpPickup) == 'function' then
                pcall(sampSendPickedUpPickup, putPickup.id)
            end
            wait(120)
            if CYCLE.state ~= 'wait_load' and CYCLE.state ~= 'load_wait_chat' then break end
            if not CYCLE.carrying then break end
            if not dialogOpen then
                setGameKeyState(16, 0)
                wait(380)
            end
        end
        if not CYCLE.enabled or CYCLE.generation ~= generation or CYCLE.rig ~= rig then return end
        if type(sampIsDialogActive) == 'function' and sampIsDialogActive() then
            if type(sampCloseCurrentDialogWithButton) == 'function' then
                sampCloseCurrentDialogWithButton(1)
            end
        end
        if CYCLE.state == 'wait_load' or CYCLE.state == 'load_wait_chat' then
            CYCLE_Stop('Погрузка не подтверждена за 12 секунд')
            return
        end
        CYCLE.busy = false
    end)
end

function CYCLE_AfterLoad()
    if CYCLE.barrelCount >= CYCLE.maxBarrels then
        CYCLE.state = "enter_to_pier"; CYCLE.busy = true
        local generation = CYCLE.generation
        CYCLE.runBarrelStep(function()
            wait(400)
            if not currentDrive(generation) then return end
            if not isCharInAnyCar(PLAYER_PED) then msg('Сажусь...'); AP_EnterCar(); wait(500) end
            if not currentDrive(generation) then return end
            if not isCharInAnyCar(PLAYER_PED) then CYCLE_Stop('{FF634F}Не сел в дирижабль'); return end
            if not CYCLE.ensureEngine(generation) then
                CYCLE_Stop('Не удалось запустить двигатель после погрузки')
                return
            end
            CYCLE.state = "wait_menu_sell_pier"
            msg('Вышка: меню "2" -> Продажа нефти на пирсе')
            pressTwo("wait_menu_sell_pier", generation); wait(1600)
            if CYCLE.state == "wait_menu_sell_pier" and not sampIsDialogActive() then
                wait(200); pressTwo("wait_menu_sell_pier", generation); wait(1200)
            end
            if currentDrive(generation) and CYCLE.state == "wait_menu_sell_pier" then
                if sampIsDialogActive() then
                    local t0 = os.clock()
                    while currentDrive(generation) and CYCLE.state == "wait_menu_sell_pier"
                        and os.clock() - t0 < 3.0 do
                        wait(100)
                    end
                end
            end
            if currentDrive(generation) and (CYCLE.state == "wait_menu_sell_pier" or CYCLE.state == "enter_to_pier") then
                CYCLE.busy = false
                CYCLE_GoPier()
            end
        end)
        return
    end
    local rig = CYCLE.rig
    local generation = CYCLE.generation
    CYCLE.state = "walk_back_buy"; CYCLE.busy = true
    CYCLE.runBarrelStep(function()
        wait(200)
        if not CYCLE.enabled or CYCLE.generation ~= generation or CYCLE.rig ~= rig then return end
        if not rig then CYCLE.busy = false; CYCLE_Stop('{FF634F}Нет вышки'); return end
        if isCharInAnyCar(PLAYER_PED) then
            if not AP_ExitCar() then CYCLE_Stop('Не удалось выйти из дирижабля'); return end
            wait(200)
        end
        local px, py, pz = getCharCoordinates(PLAYER_PED)
        local refX = (rig.buyPickup and rig.buyPickup.x) or rig.x or px
        local refY = (rig.buyPickup and rig.buyPickup.y) or rig.y or py
        local refZ = (rig.buyPickup and rig.buyPickup.z) or rig.z or pz
        local buyPickup = findPickupQuick({3632}, refX, refY, refZ, 80.0)

        if not buyPickup and rig.buyPickup then
            buyPickup = {id = rig.buyPickup.id, x = rig.buyPickup.x, y = rig.buyPickup.y, z = rig.buyPickup.z}
        end
        if not buyPickup then CYCLE.busy = false; CYCLE_Stop('{FF634F}Нет buyPickup'); return end
        rig.buyPickup = {x = buyPickup.x, y = buyPickup.y, z = buyPickup.z, id = buyPickup.id}

        do
            CYCLE.buyLegit(buyPickup, generation, rig)
        end
        if CYCLE.state == 'walk_back_buy' or CYCLE.state == 'wait_buy'
            or CYCLE.state == 'buy_wait_chat' then CYCLE.busy = false end
    end)
end

function CYCLE_OnArrivePier()
    if CYCLE.busy then return end
    local generation = CYCLE.generation
    CYCLE.busy = true; CYCLE.state = "stopping_pier"
    msg('Пирс: полная остановка...')
    Tasks.start(function()
        if not currentDrive(generation) or CYCLE.state ~= "stopping_pier" then return end
        hardStopVehicle()
        AP_Stop(true); wait(120)
        if not currentDrive(generation) or CYCLE.state ~= "stopping_pier" then return end
        if not isCharInAnyCar(PLAYER_PED) then CYCLE.busy = false; CYCLE_Stop('{FF634F}Нужно быть в дирижабле'); return end
        waitFullStop(10000); wait(300)
        if not currentDrive(generation) or CYCLE.state ~= "stopping_pier" then return end
        CYCLE.state = "wait_menu_pier"
        msg('Пирс: меню "2"'); pressTwo("wait_menu_pier", generation); wait(1600)
        if currentDrive(generation) and CYCLE.state == "wait_menu_pier" and not sampIsDialogActive() then
            waitFullStop(3000); wait(200); pressTwo("wait_menu_pier", generation); wait(1200)
        end
        if not currentDrive(generation) or CYCLE.state ~= "wait_menu_pier" then return end
        CYCLE.busy = false
        if not sampIsDialogActive() then
            CYCLE.menuRetries = CYCLE.menuRetries + 1
            if CYCLE.menuRetries < 4 then CYCLE_OnArrivePier()
            else CYCLE_Stop('{FF634F}Не удалось открыть меню на пирсе') end
        end
    end)
end

function CYCLE_AfterMenuPier()
    CYCLE.state = "walk_to_pier_pickup"; CYCLE.busy = true
    local generation = CYCLE.generation
    Tasks.start(function()
        if not currentDrive(generation) or CYCLE.state ~= "walk_to_pier_pickup" then return end
        if not OWN.readyOnFoot() then CYCLE_Stop("Высадка: управление изменилось перед разгрузкой"); return end
        local px, py, pz = getCharCoordinates(PLAYER_PED)
        local unload = nil
        local findDeadline = os.clock() + 4
        while CYCLE.enabled and CYCLE.state == "walk_to_pier_pickup" and os.clock() < findDeadline do
            unload = CYCLE.findVehicleLoadPickup(CYCLE.rig or {buyPickup = nil}, 12, true, true)
            if unload then break end
            local car = findOwnCar()
            if car and doesVehicleExist(car) then
                local cx, cy, cz = getCarCoordinates(car)
                unload = getClosestPickup({19300}, cx, cy, cz, 15.0)
                if unload and unload.id then
                    local handle = sampGetPickupHandleBySampId(unload.id)
                    if handle and handle ~= 0 and doesPickupExist(handle) then
                        local x, y, z = getPickupCoordinates(handle)
                        unload = {id = unload.id, handle = handle, x = x, y = y, z = z}
                        break
                    end
                end
                unload = nil
            end
            wait(150)
        end
        if not CYCLE.enabled or CYCLE.state ~= "walk_to_pier_pickup" then return end
        if not unload then
            msg('{FF634F}Не найден пикап разгрузки 19300 у транспорта')
            CYCLE.busy = false
            return
        end
        PIER_LOAD_PICKUP = {x = unload.x, y = unload.y, z = unload.z, id = unload.id}
        msg(string.format('Разгрузка @ %.1f, %.1f id=%s', unload.x, unload.y, tostring(unload.id or "-")))

        do
            local car = findOwnCar()
            local ax, ay, az = unload.x, unload.y, unload.z or 0
            if car and doesVehicleExist(car) then
                local sx, sy, sz, md = loadApproachForOwnCar(car, unload)
                if sx then ax, ay, az = sx, sy, sz or az end
            end
            local ok = moveTo(ax, ay, az or 0, 30000, 0.5, function() return CYCLE.state == 'walk_to_pier_pickup' end, true)
            if not ok and CYCLE.enabled and CYCLE.state == "walk_to_pier_pickup" then
                wait(200)
                ok = moveTo(ax, ay, az or 0, 20000, 0.5, function() return CYCLE.state == 'walk_to_pier_pickup' end, true)
            end
            if not CYCLE.enabled then CYCLE.busy = false; return end
            if CYCLE.state ~= "walk_to_pier_pickup" and CYCLE.state ~= "wait_unload" then
                CYCLE.busy = false; return
            end
            CYCLE.state = "wait_unload"
            local t0 = os.clock()
            while CYCLE.enabled and CYCLE.state == "wait_unload" and os.clock() - t0 < 12.0 do
                local cx, cy = getCharCoordinates(PLAYER_PED)
                if d2(cx, cy, unload.x, unload.y) > 0.7 then
                    moveTo(unload.x, unload.y, unload.z or 0, 8000, 0.5, function() return CYCLE.state == 'wait_unload' end, true)
                else
                    if unload.id then pcall(sampSendPickedUpPickup, unload.id) end
                    pressAlt()
                    wait(250)
                end
                wait(50)
            end
        end
        CYCLE.busy = false
    end)
end

function CYCLE_AfterUnload()
    CYCLE.state = "walk_to_base"; CYCLE.busy = true
    CYCLE.saleSeen, CYCLE.sellPending = false, false
    Tasks.start(function()
        wait(150)
        local sx, sy, sz = PIER_SELL.x, PIER_SELL.y, PIER_SELL.z
        local near = getClosestPickup({1559}, sx, sy, sz, 1.5, PIER_LOAD_PICKUP and PIER_LOAD_PICKUP.id)
        local sell = {id = near and near.id, x = sx, y = sy, z = sz}
        msg(string.format('Продажа @ %.1f, %.1f, %.1f id=%s', sell.x, sell.y, sell.z or 0, tostring(sell.id or "-")))
        do
            local ok = moveTo(sell.x, sell.y, sell.z or sz or 0, 25000, 0.5)
            if not ok then
                msg('{FF634F}Не дошёл до продажи, ещё раз...'); wait(300)
                moveTo(sell.x, sell.y, sell.z or sz or 0, 20000, 0.5)
            end
            if not CYCLE.enabled then CYCLE.busy = false; return end
            CYCLE.state = "wait_sell"
            local t0 = os.clock()
            while CYCLE.enabled and CYCLE.state == "wait_sell" and not CYCLE.saleSeen and os.clock() - t0 < 1.5 do
                local px, py = getCharCoordinates(PLAYER_PED)
                if d2(px, py, sell.x, sell.y) > 0.6 then
                    moveTo(sell.x, sell.y, sell.z or sz or 0, 6000, 0.5)
                else
                    if sell.id then pcall(sampSendPickedUpPickup, sell.id) end
                    pressAlt()
                    wait(250)
                end
                wait(50)
            end
        end
        CYCLE.busy = false
        if CYCLE.enabled and CYCLE.state == "wait_sell" then
            CYCLE.sellPending = not CYCLE.saleSeen
            CYCLE.setBarrelCount(CYCLE.barrelCount - 1)
            CYCLE.state = "sold"
            CYCLE_SellStep()
        end
    end)
end

function CYCLE_SellStep()
    if CYCLE.barrelCount <= 0 then
        if CYCLE.state == 'enter_to_next' then return end
        CYCLE.state = 'enter_to_next'
        msg('{32CD32}Все бочки проданы -> следующая вышка')
        CYCLE.busy = true
        local generation = CYCLE.generation
        Tasks.start(function()
            wait(600)
            if not currentDrive(generation) then return end
            if not isCharInAnyCar(PLAYER_PED) then AP_EnterCar(); wait(500) end
            if not currentDrive(generation) then return end
            if not isCharInAnyCar(PLAYER_PED) then
                CYCLE_Stop('{FF634F}Не сел в дирижабль'); return
            end
            if not CYCLE.ensureEngine(generation) then
                CYCLE_Stop('Не удалось запустить двигатель после выгрузки')
                return
            end
            CYCLE.busy = false
            CYCLE_NextRig()
        end)
        return
    end
    msg(string.format('Продано, осталось разгрузить: %d', CYCLE.barrelCount))
    CYCLE.state = "walk_back_pier"; CYCLE.busy = true
    Tasks.start(function()
        wait(150)
        local pickup = nil
        local findDeadline = os.clock() + 4
        while CYCLE.enabled and CYCLE.state == "walk_back_pier" and os.clock() < findDeadline do
            pickup = CYCLE.findVehicleLoadPickup(CYCLE.rig or {}, 12, true, true)
            if pickup then break end
            wait(150)
        end
        if not CYCLE.enabled or CYCLE.state ~= "walk_back_pier" then CYCLE.busy = false; return end
        if not pickup then
            msg('{FF634F}Не найден пикап разгрузки 19300 у транспорта')
            CYCLE.busy = false
            return
        end
        PIER_LOAD_PICKUP = {x = pickup.x, y = pickup.y, z = pickup.z, id = pickup.id}
        msg(string.format('Иду к пикапу разгрузки @ %.1f, %.1f', pickup.x, pickup.y))
        do
            local car = findOwnCar()
            local ax, ay, az = pickup.x, pickup.y, pickup.z or 0
            if car and doesVehicleExist(car) then
                local sx, sy, sz = loadApproachForOwnCar(car, pickup)
                if sx then ax, ay, az = sx, sy, sz or az end
            end
            local ok = moveTo(ax, ay, az or 0, 25000, 0.5, function() return CYCLE.state == "walk_back_pier" end, true)
            if CYCLE.enabled and CYCLE.state == "walk_back_pier" and not ok then
                wait(200)
                ok = moveTo(ax, ay, az or 0, 20000, 0.5, function() return CYCLE.state == "walk_back_pier" end, true)
            end
            if not CYCLE.enabled then CYCLE.busy = false; return end
            if CYCLE.state ~= "walk_back_pier" and CYCLE.state ~= "wait_unload" then CYCLE.busy = false; return end
            CYCLE.state = "wait_unload"
            local t0 = os.clock()
            while CYCLE.enabled and CYCLE.state == "wait_unload" and os.clock() - t0 < 10.0 do
                local px, py = getCharCoordinates(PLAYER_PED)
                if d2(px, py, pickup.x, pickup.y) > 0.7 then
                    moveTo(pickup.x, pickup.y, pickup.z or 0, 6000, 0.5, function() return CYCLE.state == 'wait_unload' end, true)
                else
                    if pickup.id then pcall(sampSendPickedUpPickup, pickup.id) end
                    pressAlt()
                    wait(250)
                end
                wait(50)
            end
        end
        CYCLE.busy = false
    end)
end

function OWN.exitCurrent(exit)
    return exit and exit == OWN.menuExit and currentDrive(exit.generation)
        and CYCLE.state == "exit_after_menu" and CYCLE.rig == exit.rig
        and CYCLE.cycleAction == exit.action and OWN.car == exit.car
end

function OWN.readyOnFoot()
    if not doesCharExist(PLAYER_PED) or isCharInAnyCar(PLAYER_PED) then return false, "персонаж не вышел из ТС" end
    if isCharOnFoot and not isCharOnFoot(PLAYER_PED) then return false, "персонаж ещё не на ногах" end
    if OWN.frozen or (isPlayerControlOn and PLAYER_HANDLE ~= nil and not isPlayerControlOn(PLAYER_HANDLE)) then
        return false, "управление ещё заблокировано"
    end
    if sampIsDialogActive() or sampIsChatInputActive() or isPauseMenuActive() then
        return false, "открыт диалог, чат или меню паузы"
    end
    return true
end

function OWN.exitTick(exit)
    if not OWN.exitCurrent(exit) then
        OWN.menuExit = nil
        if CYCLE.state == "exit_after_menu" then CYCLE_Stop("Высадка: изменился рейс") end
        return
    end
    if not isSampAvailable() or sampGetGamestate() ~= 3 or not doesCharExist(PLAYER_PED)
        or not sampIsLocalPlayerSpawned() or not doesVehicleExist(exit.car) then
        CYCLE_Stop("Высадка: потеряно соединение, персонаж или транспорт")
        return
    end
    local now = os.clock()
    local seated = isCharInAnyCar(PLAYER_PED)
    if seated and storeCarCharIsInNoSave(PLAYER_PED) ~= exit.car then
        CYCLE_Stop("Высадка: изменился транспорт")
        return
    end
    local ready, reason = OWN.readyOnFoot()
    if now - exit.started >= 8 then
        local why = exit.events == 0 and "нет команды сервера" or reason or "состояние не стабилизировалось"
        CYCLE_Stop(("Высадка: %s за 8 с (RemoveFromVehicle: %d)"):format(why, exit.events))
        return
    end
    if exit.events == 0 or not ready then
        exit.stable = nil
        return
    end
    if not exit.last or now - exit.last > 0.4 then exit.stable = nil end
    exit.last = now
    exit.stable = exit.stable or now
    if now - exit.stable < 1.0 then return end
    OWN.menuExit = nil
    OWN.outAt = now + 0.5
    print(("[NexaOilBot] Высадка завершена: %s, RemoveFromVehicle=%d, %.2f с"):format(
        exit.action, exit.events, now - exit.started))
    if exit.action == "unload" then CYCLE_AfterMenuPier() else CYCLE_AfterMenuRig() end
end

function CYCLE_Tick()
    if not CYCLE.enabled then return end
    if OWN.menuExit then OWN.exitTick(OWN.menuExit); return end
    if AP.active then return end
    if CYCLE.busy then return end
    local px, py = getCharCoordinates(PLAYER_PED)
    if CYCLE.state == "to_rig" and CYCLE.rig then
        local tx, ty = CYCLE.rig.x, CYCLE.rig.y
        if AP.finalX then tx, ty = AP.finalX, AP.finalY end
        if d2(px, py, tx, ty) < 12 then
            CYCLE.busy = true
            Tasks.start(function()
                CYCLE.busy = false
                CYCLE_OnArriveRig()
            end)
        end
    elseif CYCLE.state == "to_pier" then
        local distP = d2(px, py, PIER_COORDS.x, PIER_COORDS.y)
        local arrived = AP._pierArrived or (distP < 22)
        if arrived then
            AP._pierArrived = false
            if AP.active then AP_Stop(true) end
            CYCLE.busy = true
            Tasks.start(function()
                wait(100)
                CYCLE.busy = false
                if CYCLE.enabled and CYCLE.state == "to_pier" then
                    CYCLE_OnArrivePier()
                end
            end)
        end
    end
end

local cachedMetrics
function uiMetrics()
    local sx, sy = getScreenResolution()
    if type(sx) ~= 'number' or sx <= 0 then sx = 1280 end
    if type(sy) ~= 'number' or sy <= 0 then sy = 720 end
    local scale = math.floor(tonumber(ini and ini.set and ini.set.uiScale) or 2)
    if scale < 1 or scale > 3 then scale = 2 end
    local scaleMap = {
        [1] = { w = 0.72, h = 0.55, maxW = 960,  maxH = 540 },
        [2] = { w = 0.78, h = 0.64, maxW = 1100, maxH = 700 },
        [3] = { w = 0.92, h = 0.78, maxW = 1400, maxH = 880 },
    }
    local sm = scaleMap[scale] or scaleMap[2]
    if not cachedMetrics
        or cachedMetrics.sx ~= sx
        or cachedMetrics.sy ~= sy
        or cachedMetrics.uiScale ~= scale then
        cachedMetrics = {
            sx = sx, sy = sy,
            uiScale = scale,
            menuW = math.max(640, math.min(sm.maxW, math.floor(sx * sm.w))),
            menuH = math.max(340, math.min(sm.maxH, math.floor(sy * sm.h))),
        }
    end
    return cachedMetrics
end
local llimit,dlimit=0,0; local lstart,dstart=0,0; local ltimer,dtimer=0,0
local curTab=1
local new=imgui.new
local bool={
    WinState=new.bool(),
    LicenseWinState=new.bool(false),
    apSmartLane=new.bool(ini.set.apSmartLane == true),
    sortByOil=new.bool(ini.set.sortByOil ~= false),
    showHUD=new.bool(ini.set.showHUD ~= false),
    hotkeyEnabled=new.bool(ini.set.hotkeyEnabled),
}

local themeUI = new.int(tonumber(ini.set.uiTheme) or 0)
local uiScaleUI = new.int(math.floor(tonumber(ini.set.uiScale) or 2))
local hotkeyCapture, hotkeyEscapeUp = false, false
local hotkeyNames = {
    [0x01]='Mouse1', [0x02]='Mouse2', [0x04]='Mouse3', [0x05]='Mouse4', [0x06]='Mouse5',
    [0x08]='Backspace', [0x09]='Tab', [0x0D]='Enter', [0x10]='Shift', [0x11]='Ctrl',
    [0x12]='Alt', [0x13]='Pause', [0x14]='Caps Lock', [0x20]='Space',
    [0x21]='Page Up', [0x22]='Page Down', [0x23]='End', [0x24]='Home',
    [0x25]='Left', [0x26]='Up', [0x27]='Right', [0x28]='Down',
    [0x2C]='Print Screen', [0x2D]='Insert', [0x2E]='Delete',
    [0x6A]='Num *', [0x6B]='Num +', [0x6D]='Num -', [0x6E]='Num .', [0x6F]='Num /',
    [0x90]='Num Lock', [0x91]='Scroll Lock',
    [0xBA]=';', [0xBB]='=', [0xBC]=',', [0xBD]='-', [0xBE]='.', [0xBF]='/',
    [0xC0]='`', [0xDB]='[', [0xDC]='Backslash', [0xDD]=']', [0xDE]="'",
}

local function hotkeyName(code)
    code = tonumber(code) or 0x58
    if code >= 0x30 and code <= 0x39 then return string.char(code) end
    if code >= 0x41 and code <= 0x5A then return string.char(code) end
    if code >= 0x60 and code <= 0x69 then return 'Num ' .. tostring(code - 0x60) end
    if code >= 0x70 and code <= 0x87 then return 'F' .. tostring(code - 0x6F) end
    return hotkeyNames[code] or string.format('VK %02X', code)
end

local priceBufs = {}

function CYCLE.resetCargoSession()
    OWN.menuExit, OWN.expectedVehicleExit, OWN.vehicleExitEventAt = nil, false, 0
    OWN.frozen, OWN.frozenAt = false, nil
    CYCLE.setBarrelCount(0)
    boolStats.objectcheck = false
    if CYCLE.enabled then CYCLE_Stop('Соединение изменилось. Погрузка остановлена') end
end

sampev.onInitGame = CYCLE.resetCargoSession
sampev.onGamemodeRestart = CYCLE.resetCargoSession

function OWN.phantomTick()
    if OWN.menuExit then return end
    local car = OWN.car
    if not (car and doesVehicleExist(car)) then
        car = findOwnCar and findOwnCar() or nil
    end
    if car and doesVehicleExist(car) then
        local ok, model = pcall(getCarModel, car)
        if not (ok and model == 9200) then car = nil end
    else
        car = nil
    end
    local want = CYCLE.enabled and car and not isCharInAnyCar(PLAYER_PED)
    if isCharInAnyCar(PLAYER_PED) then
        if OWN.phantom then OWN.phantomOff() end
        return
    end
    if want then
        OWN.phantom = car
        pcall(setCarCollision, car, false)
        pcall(freezeCarPosition, car, true)
    else
        OWN.phantomOff()
    end
end

function OWN.phantomOff()
    local car = OWN.phantom
    if not car then return end
    OWN.phantom = nil
    if doesVehicleExist(car) then
        setCarCollision(car, true)
        freezeCarPosition(car, false)
    end
end

function GPS.autoTick()
    if not CYCLE.enabled then return end
    if GPS.autoFrom ~= GPS.last then
        GPS.autoFrom = GPS.last
        GPS.autoEvery = math.random(30 * 60, 40 * 60)
    end
    if os.clock() - GPS.last < GPS.autoEvery then return end
    if not AP.active or sampIsDialogActive() or sampIsChatInputActive() then return end
    requestGPS(true)
end

local function runClientTicks()
    local connected = isSampAvailable() and sampGetGamestate() == 3
    if not connected then CYCLE.resetCargoSession() end
    while true do
        wait(0)
        local online = isSampAvailable() and sampGetGamestate() == 3
        if connected and not online then CYCLE.resetCargoSession() end
        connected = online
        OWN.phantomTick()
        AP_Tick()
        if online then GPS.autoTick() end
        if CYCLE.enabled and CYCLE.state == 'wait_vehicle' and isCharInAnyCar(PLAYER_PED) then
            CYCLE.water = false
            CYCLE_NextRig()
        end
        CYCLE_Tick()
        chestDownloadTick()
        if not OWN.menuExit and not OWN.isFrozen() and doesCharExist(PLAYER_PED) and not isCharInAnyCar(PLAYER_PED)
            and not sampIsChatInputActive() and not sampIsDialogActive() then
            local st = CYCLE.state or ''
            local autoSprint = CYCLE.enabled and (
                st == 'walk_to_load' or st == 'wait_load'
                or st == 'walk_to_pier_pickup' or st == 'wait_unload'
                or st == 'walk_back_pier' or st == 'walk_to_base'
                or st == 'walk_to_buy' or st == 'walk_back_buy'
            )
            local nearMark = CYCLE.footDist and CYCLE.footDist <= 8
            if (autoSprint and not nearMark) or isKeyDown(0x10) then
                setGameKeyState(21, 255)
            else
                setGameKeyState(21, 0)
            end
        end

        if dlimit ~= 0 then
            dtimer = dstart - os.time()
            if dtimer == 0 then dlimit = 0 end
        end
        if boolStats.movewin then
            ini.set.posX, ini.set.posY = getCursorPos()
            if isKeyJustPressed(1) then
                saveIni()
                boolStats.movewin = false
            end
        end
    end
end

function main()
    pcall(dayStatsLoad)
    while not isSampAvailable() do wait(50) end
    sampRegisterChatCommand('oillic', function()
        if bool and bool.LicenseWinState then
            bool.LicenseWinState[0] = not bool.LicenseWinState[0]
        end
    end)
    sampRegisterChatCommand('oilh', function()
        if LICENSE_DISABLED then
            LICENSE.active = true
            LICENSE.status = 'active'
        end
        if bool and bool.WinState then
            bool.WinState[0] = not bool.WinState[0]
            if bool.WinState[0] then
                if bool.LicenseWinState then bool.LicenseWinState[0] = false end
                print('[NexaOilBot] /oilh open, tab ' .. tostring(curTab))
            end
        end
    end)
    loadAllRoutes()
    pcall(ENC.load)
    ensureAllCases()
    pcall(chestBuildQueue, false)
    pcall(startUiAssetPreload)
    msgChat('{FFFFFF}NexaOilBot {32CD32}v' .. tostring(thisScript().version) .. '{FFFFFF} загружен. Приятной работы!')
    msgChat('{FFFFFF}Меню: {FF634F}/oilh{FFFFFF}  |  Лицензия: {FF634F}/oillic{FFFFFF}  |  Старт: {FF634F}' .. (ini.set.hotkeyEnabled and hotkeyName(ini.set.hotkeyCode) or 'выкл'))
    Tasks.start(function()
        wait(800)
        if LICENSE_DISABLED then
            LICENSE.active = true
            LICENSE.status = 'active'
            LICENSE.message = 'dev bypass'
            return
        end
        if LICENSE.status ~= 'pending' then return end
        local key = tostring(ini.set.licenseKey or '')
        if key == '' then
            LICENSE_ApplyResult(false, {status='no_key', message='Введите ключ'})
            if bool.LicenseWinState then bool.LicenseWinState[0] = true end
            msgChat('{FFD700}Лицензия: введите ключ')
        else
            LICENSE_RunCheck(key, false, function(active)
                if not active and bool.LicenseWinState then bool.LicenseWinState[0] = true end
            end)
        end
    end)
    Tasks.start(function()
        wait(3000)
        repeat
            while not isSampAvailable() or not sampIsLocalPlayerSpawned() do wait(200) end
            wait(1000)
        until isSampAvailable() and sampIsLocalPlayerSpawned()
        requestGPS(true)
    end)

    Tasks.start(function()
        while true do
            wait(0)
            if ini.set.hotkeyEnabled and isKeyJustPressed(ini.set.hotkeyCode) and isGameWindowForeground() and isSampAvailable()
                and sampIsLocalPlayerSpawned() and not isPauseMenuActive() and not sampIsChatInputActive()
                and not sampIsDialogActive() and not sampIsCursorActive()
                and not bool.WinState[0] and not bool.LicenseWinState[0] then
                if CYCLE.enabled then
                    CYCLE_Stop('Цикл остановлен')
                else
                    prepareDrive()
                    CYCLE.water = true
                    GPS.sub = 2
                    CYCLE.maxBarrels = 23
                    CYCLE.beginSession()
                    if not isCharInAnyCar(PLAYER_PED) then
                        CYCLE.state = 'wait_vehicle'
                        msgChat('{FF634F}Сядь в дирижабль — цикл ON, жду')
                    else
                        CYCLE_NextRig()
                    end
                end
            end
        end
    end)

    Tasks.start(runClientTicks, true)
    while true do
        Tasks.tick()
        moonWait(0)
    end
end

local function readCef(bs)
    raknetBitStreamIgnoreBits(bs, 8)
    if raknetBitStreamReadInt8(bs) ~= 17 then return nil end
    raknetBitStreamIgnoreBits(bs, 32)
    local len = raknetBitStreamReadInt16(bs)
    local extra = raknetBitStreamReadInt8(bs)
    if extra ~= 0 then
        return raknetBitStreamDecodeString(bs, len + extra)
    end
    return raknetBitStreamReadString(bs, len)
end

local CEF_LAST = { moneyAt = 0, moneyVal = 0, azAt = 0, azVal = 0 }

function CEF_AddMoney(amount)
    amount = tonumber(amount) or 0
    if amount == 0 then return end
    if CYCLE and CYCLE.enabled then
        if amount < 0 and amount >= -1000000
            and (CYCLE.state == 'wait_buy' or CYCLE.state == 'buy_wait_chat') then
            CYCLE.confirmPurchase('cef', amount)
        end
        return
    end
    if amount < 0 then
        statsAddMoneySpent(-amount, false)
        return
    end
    statsAddEarned(amount, false)
    ini.set.zartoday = (ini.set.zartoday or 0) + amount
    msg(string.format('{32CD32}+$%s', tostring(amount)))
end

function CEF_AddAZ(amount)
    amount = tonumber(amount) or 0
    if amount == 0 then return end
    local now = os.clock()
    if amount == CEF_LAST.azVal and now - CEF_LAST.azAt < 1.5 then return end
    CEF_LAST.azAt, CEF_LAST.azVal = now, amount
    if amount > 0 then
        intStats.zaraz = (intStats.zaraz or 0) + amount
        intStats.azGained = (intStats.azGained or 0) + amount
        dayAdd('azIn', amount)
        ini.set.allaz = (ini.set.allaz or 0) + amount
        ini.set.azGainedAll = (ini.set.azGainedAll or 0) + amount
        ini.set.zaraztoday = (ini.set.zaraztoday or 0) + amount
        saveIni()
        msg(string.format('{32CD32}+%d AZ', amount))
    elseif amount < 0 then
        local n = -amount
        intStats.azSpent = (intStats.azSpent or 0) + n
        dayAdd('azOut', n)
        intStats.zaraz = (intStats.zaraz or 0) - n
        ini.set.azSpentAll = (ini.set.azSpentAll or 0) + n
        ini.set.allaz = (ini.set.allaz or 0) - n
        saveIni()
    end
end

function onReceivePacket(id, bs)
    if id ~= 220 then return end
    local saved = raknetBitStreamGetReadOffset(bs)
    local str = readCef(bs)
    raknetBitStreamSetReadOffset(bs, saved)
    if not str then return end
    if str:find('addMoney', 1, true) then
        print('[NexaOilBot][CEF] ' .. str)
    end
    local amount = tonumber(str:match("event%.player%.addMoney['\"]%s*,%s*`?%[(%-?%d+)%]`?"))
    if amount and amount ~= 0 then
        CEF_AddMoney(amount)
    end
end

function sampev.onShowDialog(id, style, title, b1, b2, text)
    print(string.format('[NexaOilBot][Dialog Info] ID: %s, Style: %s, Title: %s, Btn1: %s, Btn2: %s',
        tostring(id), tostring(style), stripColors(title), stripColors(b1), stripColors(b2)))
    local cleanText  = stripColors(text  or '')
    local cleanTitle = stripColors(title or '')
    if id == 19999 and cleanText:find("Вы были кикнуты", 1, true) then
        if CYCLE.enabled or AP.active then CYCLE_Stop("Сервер завершил сеанс") end
        return
    end
    if OWN.menuExit then return end
    if GPS.pending and (id == 25309 or cleanTitle:find("GPS", 1, true) or cleanTitle:find("Навигатор", 1, true)
        or cleanText:find("Нефтевышки водные", 1, true)) then
        local found = findDialogLine(text, "Нефтевышки водные")
        if found ~= nil then
            GPS.pending = false
            GPS.pendingRigs = true
            sampSendDialogResponse(id, 1, found, '')
            return false
        end
        return false
    end
    if GPS.pendingRigs and (id == 1727
        or cleanText:find("Номер бизнеса", 1, true)
        or cleanTitle:find("Всего вышек", 1, true)) then
        GPS.pendingRigs = false
        GPS.pending = false
        local parsed = 0
        for line in text:gmatch('([^\n\r]+)') do
            if GPS.applyLine(stripColors(line)) then
                parsed = parsed + 1
            end
        end
        sampCloseCurrentDialogWithButton(0)
        print(string.format('[NexaOilBot] GPS water: parsed=%d', parsed))
        return false
    end
    if not CYCLE.enabled then return {id, style, title, b1, b2, text} end
    local isMenuDialog = (id == 27051)
        or cleanText:find("Начать погрузку", 1, true)
        or cleanText:find("погрузку/разгрузку", 1, true)
        or cleanText:find("нефтебочек", 1, true)
    if isMenuDialog and (CYCLE.state == "wait_menu_rig" or CYCLE.state == "wait_menu_pier"
        or CYCLE.state == "stopping_rig" or CYCLE.state == "stopping_pier"
        or CYCLE.state == "wait_menu_sell_pier") then
        local isSellPierMenu = (CYCLE.state == "wait_menu_sell_pier")
        local isPierArrive = (CYCLE.state == "wait_menu_pier" or CYCLE.state == "stopping_pier")
        local found
        if isSellPierMenu then
            found = findDialogLine(text, {
                "Продажа нефти на пирсе",
                "нефти на пирсе",
            })
        elseif isPierArrive then
            found = findDialogLine(text, {
                "Начать погрузку/разгрузку водных нефтебочек",
                "погрузку/разгрузку водных",
                "водных нефтебочек",
            })
        else
            found = findDialogLine(text, {
                "Начать погрузку/разгрузку водных нефтебочек",
                "погрузку/разгрузку водных",
                "водных нефтебочек",
            })
        end
        if found == nil then
            found = findDialogLineAny(text, {"водных", "нефтебочек", "погрузку", "разгрузку", "пирсе"})
        end
        if found ~= nil then
            local s = CYCLE.state
            if s == "stopping_rig"  then s = "wait_menu_rig"  end
            if s == "stopping_pier" then s = "wait_menu_pier" end
            local lineCl = ''
            do
                local i = 0
                for line in text:gmatch('([^\n\r]+)') do
                    if i == found then lineCl = stripColors(line); break end
                    i = i + 1
                end
            end
            local isSellPier = (s == "wait_menu_sell_pier")
                or lineCl:find('Продажа нефти на пирсе', 1, true)
                or lineCl:find('нефти на пирсе', 1, true)
            local car = isCharInAnyCar(PLAYER_PED) and storeCarCharIsInNoSave(PLAYER_PED)
            if not car or not doesVehicleExist(car) or getDriverOfCar(car) ~= PLAYER_PED then
                CYCLE_Stop("Меню вышки: персонаж уже не за рулём")
                return
            end
            local generation, rig = CYCLE.generation, CYCLE.rig
            OWN.car = car
            releaseMenuKey()
            if isSellPier then
                CYCLE.cycleAction, CYCLE.state = "sell", "sale_after_menu"
                sampSendDialogResponse(id, 1, found, '')
                Tasks.start(function()
                    wait(450)
                    if not currentDrive(generation) or CYCLE.state ~= "sale_after_menu" or CYCLE.rig ~= rig then return end
                    if not doesVehicleExist(car) or not isCharInAnyCar(PLAYER_PED)
                        or storeCarCharIsInNoSave(PLAYER_PED) ~= car or getDriverOfCar(car) ~= PLAYER_PED then
                        CYCLE_Stop("Продажа: изменился транспорт или водитель")
                        return
                    end
                    CYCLE_GoPier()
                end)
            else
                local action = s == "wait_menu_pier" and "unload" or "load"
                CYCLE.cycleAction = action
                CYCLE.state = "exit_after_menu"
                CYCLE.busy = true
                OWN.expectedVehicleExit = true
                OWN.vehicleExitEventAt = 0
                OWN.menuExit = nil
                OWN.phantomOff()
                OWN.releaseExitKeys()
                sampSendDialogResponse(id, 1, found, '')
                Tasks.start(function()
                    wait(350)
                    if not currentDrive(generation) or CYCLE.rig ~= rig then return end
                    if isCharInAnyCar(PLAYER_PED) then
                        if not AP_ExitCar() then
                            if currentDrive(generation) then
                                CYCLE_Stop('Не удалось выйти из дирижабля после меню')
                            end
                            return
                        end
                    end
                    wait(300)
                    if not currentDrive(generation) or CYCLE.rig ~= rig then return end
                    pcall(OWN.phantomOff)
                    if action == "unload" then
                        CYCLE_AfterMenuPier()
                    else
                        CYCLE_AfterMenuRig()
                    end
                end)
            end
            return false
        end
        sampCloseCurrentDialogWithButton(0)
        CYCLE_Stop('{FF634F}Нет пункта погрузки')
        return false
    end
    local isBuyDialog = (id == 978)
        or cleanTitle:find("Покупка бочки", 1, true)
        or (cleanText:find("купить бочку", 1, true) or cleanText:find("Купить бочку", 1, true))
        or cleanText:find("100.0 л", 1, true)

    if isBuyDialog then
        print(string.format('[NexaOilBot] диалог покупки id=%d state=%s', id, tostring(CYCLE.state)))
    end

    if isBuyDialog and (CYCLE.state == "wait_buy"
        or ((CYCLE.state == "walk_to_buy" or CYCLE.state == "walk_back_buy"
            or CYCLE.state == "buy_wait_chat"))) then
        local price = parseCashAmount(cleanText)
        intStats.lastBuyPrice  = tonumber(price) or 0
        intStats.lastBuyWater  = true
        CYCLE.buyStatsCounted = false
        CYCLE.state = "buy_wait_chat"
        sampSendDialogResponse(id, 1, 0, '')
        return false
    end
    local isSlotDialog = id == 27282 or cleanTitle:find("Бочки в транспорте", 1, true)
    if isSlotDialog and CYCLE.enabled then
        local targetAction
        if CYCLE.cycleAction == "unload" then
            targetAction = "Забрать"
        elseif CYCLE.cycleAction == "load" then
            targetAction = "Положить"
        else
            targetAction = (CYCLE.state == "wait_menu_pier"
                            or CYCLE.state == "stopping_pier")
                           and "Забрать" or "Положить"
        end

        local foundIdx = -1
        local idx = 0
        for line in text:gmatch('([^\n\r]+)') do
            local cleanLine = line:gsub('%{.-%}', '')
            if cleanLine:find(targetAction, 1, true) then
                if foundIdx == -1 then foundIdx = idx end
            end
            idx = idx + 1
        end
        if foundIdx ~= -1 then
            
            sampSendDialogResponse(id, 1, foundIdx, '')
            return false
        end
        local buying = CYCLE.state == 'wait_buy' or CYCLE.state == 'buy_wait_chat'
            or CYCLE.state == 'walk_to_buy' or CYCLE.state == 'walk_back_buy'
        if buying then
            print(string.format('[NexaOilBot] слот-диалог покупки id=%d state=%s: выбираю слот 1',
                id, tostring(CYCLE.state)))
            sampSendDialogResponse(id, 1, 0, '')
            return false
        end
        print(string.format('[NexaOilBot] слоты: нет "%s" (cycleAction=%s)',
            targetAction, tostring(CYCLE.cycleAction)))
        for line in text:gmatch('([^\n\r]+)') do
            print('   [slot] ' .. line:gsub('%{.-%}', ''):gsub('\t', ' | '))
        end
        sampCloseCurrentDialogWithButton(0)
        return false
    end
    if CYCLE.enabled and (id == 27051 or id == 25380 or id == 978 or id == 27282) then
        sampCloseCurrentDialogWithButton(0)
        return false
    end

    return {id, style, title, b1, b2, text}
end

function parseChestAmount(s)
    if not s then return 1 end
    local n = s:match("%((%d+)%s*шт")
        or s:match("(%d+)%s*шт")
        or s:match("[xхXx]%s*(%d+)")
    n = tonumber(n)
    if n and n > 0 and n < 10000 then return n end
    return 1
end

function findChestIdByName(s)
    if not s or s == "" then return nil end
    local bestId, bestLen = nil, 0
    for id, name in pairs(allCases) do
        if type(name) == "string" and #name > bestLen and s:find(name, 1, true) then
            bestId, bestLen = id, #name
        end
    end
    return bestId
end

function sampev.onServerMessage(color, text)
    local t = stripColors(text)
    if t:find('В инвентарь добавлен предмет:', 1, true)
        and t:find('item9695', 1, true) then
        intStats.stampSession = (tonumber(intStats.stampSession) or 0) + 1
        dayAdd('stamps', 1)
        ini.set.stampAll = (tonumber(ini.set.stampAll) or 0) + 1
        pcall(saveIni)
    end

    if CYCLE.enabled and t:find('Требуется полная остановка', 1, true) then
        if CYCLE.state == "wait_menu_rig" or CYCLE.state == "wait_menu_pier"
            or CYCLE.state == "stopping_rig" or CYCLE.state == "stopping_pier" then
            local generation = CYCLE.generation
            local menuState = "wait_menu_rig"
            if CYCLE.state == "wait_menu_pier" or CYCLE.state == "stopping_pier" then
                menuState = "wait_menu_pier"
            elseif CYCLE.state == "wait_menu_sell_pier" then
                menuState = "wait_menu_sell_pier"
            end
            Tasks.start(function()
                wait(100)
                if not currentDrive(generation) or CYCLE.state ~= menuState then return end
                waitFullStop(5000); wait(400)
                if currentDrive(generation) and CYCLE.state == menuState then
                    msg('Остановились - жму "2"'); pressTwo(menuState, generation)
                end
            end)
        end
    end

    if CYCLE.enabled and (CYCLE.state == 'wait_buy' or CYCLE.state == 'buy_wait_chat') and (
        t:find('уже есть бочка', 1, true)
        or t:find('У вас в руках бочка', 1, true)
        or t:find('в руках бочка', 1, true)
        or t:find('бочка уже у вас', 1, true)
        or (t:find('бочк', 1, true) and t:find('в руках', 1, true))
    ) then
        CYCLE.confirmPurchase('chat', 0)
    end
    if CYCLE.enabled and (
        t:find('недостаточно бочек', 1, true)
        or t:find('недостаточно нефти', 1, true)
        or t:find('нет бочек с топливом', 1, true)
        or (t:find('недостаточно', 1, true) and t:find('бочк', 1, true))
    ) then
        local st = CYCLE.state or ''
        if OWN.menuExit then
            CYCLE_Stop("Погрузка или разгрузка недоступна во время высадки")
            return
        end
        if st == 'wait_buy' or st == 'buy_wait_chat' or st == 'walk_to_buy'
            or st == 'walk_back_buy' or st == 'wait_menu_rig' then
            msg('{FFD700}На вышке нет бочек -> к следующей')
            local generation, rig = CYCLE.generation, CYCLE.rig
            Tasks.start(function()
                if not currentDrive(generation) or CYCLE.rig ~= rig or CYCLE.state ~= st then return end
                pcall(CYCLE_SkipEmptyRig)
            end)
        end
    end
    if t:find('Вы успешно купили бочку.', 1, true) then
        if not CYCLE.confirmPurchase('chat') then
            boolStats.objectcheck = true
            local cost = tonumber(intStats.lastBuyPrice) or 0
            if cost > 0 then
                statsAddMoneySpent(cost, true)
                intStats.lastBuyPrice = 0
            end
        end
    end

    local loading = CYCLE.state == 'wait_load' or CYCLE.state == 'load_wait_chat'
        or ((CYCLE.state == 'loading' or CYCLE.state == 'walk_to_load'))
    local loaded = t == '[Информация] Вы успешно загрузили бочку.'
        or t:match('^%s*%[Информация%]%s*Вы успешно загрузили бочку%.%s*$') ~= nil
    if loaded and (not CYCLE.enabled or (loading and CYCLE.carrying and true)) then
        boolStats.objectcheck = false
        CYCLE.carrying = false
        CYCLE.loadRecoveries = 0
        CYCLE.setBarrelCount(CYCLE.barrelCount + 1)
        msg(string.format('{32CD32}Загружено: %d/%d', CYCLE.barrelCount, CYCLE.maxBarrels))
        if CYCLE.enabled then
            do
                local generation, rig = CYCLE.generation, CYCLE.rig
                CYCLE.state = 'load_confirmed'
                Tasks.start(function()
                    wait(150)
                    if CYCLE.enabled and CYCLE.generation == generation and CYCLE.rig == rig
                        and CYCLE.state == 'load_confirmed' and not CYCLE.carrying then
                        CYCLE_AfterLoad()
                    end
                end)
            end
        end
    end

    if CYCLE.enabled and (
        t:find('успешно разгрузили', 1, true)
        or t:find('успешно забрали бочку', 1, true)
        or t:find('Вы забрали бочку', 1, true)
        or t:find('успешно выгрузили', 1, true)
        or (t:find('бочк', 1, true) and t:find('из кузова', 1, true))
    ) then
        if CYCLE.state == "wait_unload" or CYCLE.state == "unload_wait_chat" or CYCLE.state == "walk_back_pier" then
            msg('{32CD32}Бочка в руках -> продажа')
            CYCLE.state = "unload_confirmed"
            Tasks.start(function() wait(200); if CYCLE.enabled then CYCLE_AfterUnload() end end)
        end
    end
    if CYCLE.enabled and (t == '[Информация] Вы взяли бочку.' or t:find('[Информация] Вы взяли бочку.', 1, true)) then
        local st = CYCLE.state
        if st == "wait_unload" or st == "unload_wait_chat" or st == "walk_to_pier_pickup" or st == "walk_back_pier" then
            msg('{32CD32}Бочка взята -> иду продавать')
            CYCLE.state = "unload_confirmed"
            Tasks.start(function() wait(200); if CYCLE.enabled then CYCLE_AfterUnload() end end)
        end
    end
    if CYCLE.enabled and t:find('уже есть бочка', 1, true) then
        local st = CYCLE.state
        if st == "wait_unload" or st == "unload_wait_chat" or st == "walk_to_pier_pickup" or st == "walk_back_pier" then
            if CYCLE.sellPending then
                CYCLE.sellPending = false
                CYCLE.setBarrelCount(CYCLE.barrelCount + 1)
            end
            CYCLE.state = "unload_confirmed"
            Tasks.start(function() wait(200); if CYCLE.enabled then CYCLE_AfterUnload() end end)
        end
    end
    local isSold = t:find('Вы успешно продали бочку с', 1, true)
        or t:find('[Информация] Вы успешно продали бочку', 1, true)
    if isSold then
        CYCLE.saleSeen, CYCLE.sellPending = true, false
        if not CYCLE.enabled then CYCLE.setBarrelCount(CYCLE.barrelCount - 1) end
        local money = parseCashAmount(t)
        if money and money > 0 then
            statsAddEarned(money, true)
            msg(string.format('{32CD32}+$%s (продажа бочки)', tostring(money)))
        end
        local G = t:match('получили (%d+) AZ%-Coins')
            or t:match('получили (%d+) AZ')
            or t:match('%+(%d+)%s*AZ')
        if G then
            dlimit = dlimit + 1
            if dlimit == 1 then dstart = os.time() + 60 * (tonumber(ini.set.cd) or 60) end
            CEF_AddAZ(tonumber(G) or 0)
        end
    end
    if t:find('Бонус зарплаты', 1, true) or (t:find('активный бонус', 1, true) and t:find('AZ', 1, true)) then
        local az = t:match('%+(%d+)%s*AZ') or t:match('(%d+)%s*AZ%s*coins') or t:match('(%d+)%s*AZ%-?[Cc]oins')
        az = tonumber(az)
        if az and az > 0 and az < 1000 then
            CEF_AddAZ(az)
            print(string.format('[NexaOilBot] salary bonus +%d AZ', az))
        end
    end
    local isLuckyLegendaryAnnouncement =
        t:find("[Удача]", 1, true) ~= nil
        and t:find("Игрок ", 1, true) ~= nil
        and t:find("использовал", 1, true) ~= nil
        and t:find("выиграл легендарный приз", 1, true) ~= nil

    if not isLuckyLegendaryAnnouncement then
    local amount = parseChestAmount(t)
    local added = false
    CHEST_RECENT = CHEST_RECENT or {}

    local function chestAddOnce(cid, amt)
        if not cid then return false end
        local now = os.clock()
        local key = tostring(cid) .. ':' .. tostring(amt or 1)
        local last = CHEST_RECENT[key]
        if last and (now - last) < 4.0 then return false end
        CHEST_RECENT[key] = now
        chestAdd(cid, amt)
        return true
    end

    if t:find(":item", 1, true) then
        for idStr in t:gmatch(":item(%d+):") do
            local cid = tonumber(idStr)
            if cid and allCases[cid] then
                if chestAddOnce(cid, amount) then added = true end
            end
        end
    end

    if not added and (
        t:find("пункт выдачи", 1, true)
        or t:find("пришла посылка", 1, true)
        or t:find("Получено вознаграждение", 1, true)
        or t:find("/storage", 1, true)
    ) then
        local cid = nil
        if t:find("Получено вознаграждение", 1, true) then
            local rewName = t:match("Получено вознаграждение:%s*(.+)")
            if rewName then
                rewName = rewName:match("^([^%.%c]+)") or rewName
                rewName = rewName:gsub("^%s+", ""):gsub("%s+$", "")
                rewName = rewName:gsub("%s*%(%d+%s*шт[^)]*%)%s*$", "")
                cid = findChestIdByName(rewName)
            end
        end
        cid = cid or findChestIdByName(t)
        if cid and chestAddOnce(cid, amount) then added = true end
    end
    end
end

function sampev.onCreate3DText(id, color, pos, dist, los, ap, av, text)
    local t = stripColors(text)
    local num, oil, maxOil = t:match("Нефтевышка №(%d+)\nЗапас нефти:%s*(%d+)%s*/%s*(%d+)")
    if not num then num, oil, maxOil = t:match("Нефтевышка[^\n]-№(%d+).-[Зз]апас нефти:%s*(%d+)%s*/%s*(%d+)") end
    if num then
        local n = tonumber(num)
        local rig = nil
        for _, r in ipairs(WATER_RIGS) do
            if r.bizNumber == n then rig = r; break end
        end
        if rig then
            rig.buyPickup = {x = pos.x, y = pos.y, z = pos.z}
            rig.liters = tonumber(oil) or rig.liters
            rig.max = tonumber(maxOil) or rig.max
            local c = t:match("Стоимость за 500 литров %(бочка%)%:%s*(%d+)")
            if c then rig.barrelCost = tonumber(c) end
        end
    end

    if t:find("Погрузка/разгрузка", 1, true) and t:find("нефтебочек", 1, true) then
        local exists = false
        for _, p in ipairs(LOAD_PICKUPS) do
            if getDistanceBetweenCoords3d(p.x, p.y, p.z, pos.x, pos.y, pos.z) < 5 then exists = true; break end
        end
        if not exists then LOAD_PICKUPS[#LOAD_PICKUPS + 1] = {x = pos.x, y = pos.y, z = pos.z} end
        local dPier = getDistanceBetweenCoords3d(pos.x, pos.y, pos.z, PIER_COORDS.x, PIER_COORDS.y, PIER_COORDS.z)
        if dPier > 50 then
            local best, bestD = nil, 80
            for _, rig in ipairs(GROUND_RIGS) do
                local rx, ry = rig.x, rig.y
                if rig.buyPickup then rx, ry = rig.buyPickup.x, rig.buyPickup.y end
                local d = d2(pos.x, pos.y, rx, ry)
                if d < bestD then bestD, best = d, rig end
            end
            if best then best.loadPickup = {x = pos.x, y = pos.y, z = pos.z} end
        else PIER_LOAD_PICKUP = {x = pos.x, y = pos.y, z = pos.z} end
    end
    if t:find("Нефтебаза SAN-FIERRO", 1, true) or t:find("Нефтебаза", 1, true)
        or t:find("Скупка", 1, true) then
    end
end

function sumFormat(amount)
    if amount == nil then return "0" end
    if type(amount) == "number" then
        if amount ~= amount or amount == math.huge or amount == -math.huge then return "0" end
        amount = string.format("%.0f", amount)
    else
        amount = tostring(amount)
    end
    amount = amount:gsub("%s+", ""):gsub(",", ".")
    local sign = ""
    if amount:sub(1, 1) == "-" then sign = "-"; amount = amount:sub(2) end
    local ip, dec = amount:match("^(%d+)%.?(%d*)$")
    if not ip then return sign .. amount end
    local fi = ""
    local len = #ip
    for i = 1, len do
        fi = fi .. ip:sub(i, i)
        if (len - i) % 3 == 0 and i ~= len then fi = fi .. " " end
    end
    return sign .. fi
end

function caseSet(mode, caseParam)
    if mode==0 then
        local c=0
        for _,d in pairs(OilHelperJSON) do if d.type=='Case' and d.larecCost then c=d.larecCost*d.larecKolvo+c end end
        return c
    elseif mode==1 then
        for _,d in pairs(OilHelperJSON) do if d.type=='Case' then d.larecKolvo=0 end end
        save()
    elseif mode==2 then
        local amount = 1
        if type(caseParam) == "table" then
            amount = tonumber(caseParam.amount) or 1
            caseParam = caseParam.id
        end
        caseParam = tonumber(caseParam)
        amount = math.max(1, tonumber(amount) or 1)
        if not caseParam or not allCases[caseParam] then return false end
        local add = true
        for _, d in pairs(OilHelperJSON) do
            if d.type == 'Case' and d.larecID and tonumber(d.larecID) == caseParam then
                d.larecKolvo = (tonumber(d.larecKolvo) or 0) + amount
                save(); add = false; break
            end
        end
        if add then
            table.insert(OilHelperJSON, {
                type = 'Case',
                larecName = tostring(allCases[caseParam]),
                larecID = caseParam,
                larecCost = 0,
                larecKolvo = amount,
            })
            save()
        end
        return true
    elseif mode==3 then
        local c=0
        for _,d in pairs(OilHelperJSON) do if d.type=='Case' and d.larecKolvo then c=d.larecKolvo+c end end
        return c
    end
end

function chestAdd(id, amount)
    id = tonumber(id)
    amount = math.max(1, tonumber(amount) or 1)
    if not id or not allCases[id] then return end
    if caseSet(2, {id = id, amount = amount}) then
        local name = allCases[id]
        if amount > 1 then
            msg(string.format('{32CD32}Ларец: {FFFFFF}%s {FFD700}x%d', name, amount))
        else
            msg(string.format('{32CD32}Ларец: {FFFFFF}%s', name))
        end
    end
end

local HUD_MOVE = { active = false, lastClick = 0 }

function hudSafeText(s)
    s = tostring(s or "")
    local ok, out = pcall(u8, s)
    if ok and type(out) == "string" then return out end
    return s
end

local C

local lastHudError
local hudFrame = imgui.OnFrame(
    function()
        return bool.showHUD[0] and (CYCLE.enabled or HUD_MOVE.active) and not bool.WinState[0]
    end,
    function(self)
        local colors, styles, began = 0, 0, false
        local ok, err = pcall(function()
            self.HideCursor = not HUD_MOVE.active

            local metrics = uiMetrics()
            local sizeX, sizeY = metrics.sx, metrics.sy
            local winW = math.min(270, sizeX)
            local hx = tonumber(ini.set.posX) or (sizeX - winW - 20)
            local hy = tonumber(ini.set.posY) or (sizeY * 0.32)
            if HUD_MOVE.active then
                local cx, cy = getCursorPos()
                hx = math.max(0, math.min(cx, sizeX - winW))
                hy = math.max(0, math.min(cy, sizeY - 180))
                ini.set.posX, ini.set.posY = hx, hy
                imgui.SetNextWindowPos(imgui.ImVec2(hx, hy), imgui.Cond.Always)
                if isKeyJustPressed(1) then
                    HUD_MOVE.active = false
                    saveIni()
                    msg('HUD зафиксирован')
                end
            else
                hx = math.max(0, math.min(hx, sizeX - winW))
                hy = math.max(0, math.min(hy, sizeY - 180))
                imgui.SetNextWindowPos(imgui.ImVec2(hx, hy), imgui.Cond.Always)
                if isKeyJustPressed(1) then
                    local now = os.clock()
                    if now - HUD_MOVE.lastClick < 0.35 then
                        local mx, my = getCursorPos()
                        if mx >= hx and mx <= hx + winW + 20 and my >= hy and my <= hy + 180 then
                            HUD_MOVE.active = true
                            msg('Перемещение HUD: кликни ЛКМ чтобы закрепить')
                        end
                    end
                    HUD_MOVE.lastClick = now
                end
            end

            imgui.PushStyleColor(imgui.Col.WindowBg, imgui.ImVec4(0.03, 0.04, 0.06, 0.78))
            colors = 1
            imgui.PushStyleColor(imgui.Col.Border, imgui.ImVec4(0.98, 0.39, 0.31, 0.85))
            colors = 2
            imgui.PushStyleColor(imgui.Col.PlotHistogram, imgui.ImVec4(0.98, 0.55, 0.25, 1.0))
            colors = 3
            imgui.PushStyleVarFloat(imgui.StyleVar.WindowRounding, 11.0)
            styles = 1
            imgui.PushStyleVarVec2(imgui.StyleVar.WindowPadding, imgui.ImVec2(10, 8))
            styles = 2

            local flags = imgui.WindowFlags.NoDecoration
                + imgui.WindowFlags.AlwaysAutoResize
                + imgui.WindowFlags.NoFocusOnAppearing
                + imgui.WindowFlags.NoNav
                + imgui.WindowFlags.NoSavedSettings
            if not HUD_MOVE.active then
                flags = flags + imgui.WindowFlags.NoInputs
            end

            imgui.Begin('##nexahud', nil, flags)
            began = true

            local modeTag = '[LEGIT]'
            imgui.TextColored(C.accent, 'NexaOilBot')
            imgui.SameLine()
            if CYCLE.enabled then
                imgui.TextColored(imgui.ImVec4(0.30, 0.85, 0.30, 1.0), '%s', hudSafeText('работает'))
            else
                imgui.TextColored(imgui.ImVec4(0.70, 0.70, 0.70, 1.0), '%s', hudSafeText('стоп'))
            end
            imgui.SameLine()
            do
                imgui.TextColored(imgui.ImVec4(0.30, 0.85, 0.30, 1.0), '%s', modeTag)
            end
            imgui.Separator()

            imgui.TextColored(imgui.ImVec4(0.75, 0.75, 0.85, 1.0), '%s', hudSafeText('Этап:'))
            imgui.SameLine()
            imgui.TextUnformatted(hudSafeText(stateToHuman(CYCLE.state) or "-"))
            local maxB = math.max(1, CYCLE.maxBarrels or 23)
            local curB = math.max(0, math.min(maxB, CYCLE.barrelCount or 0))
            local frac = curB / maxB
            imgui.ProgressBar(frac, imgui.ImVec2(240, 18), string.format("%d / %d", curB, maxB))
            local netMoney = (tonumber(intStats.zarmon) or 0) - (tonumber(intStats.moneySpent) or 0)
            imgui.TextColored(imgui.ImVec4(0.55, 0.95, 0.55, 1.0), '%s',
                hudSafeText(string.format('Чистыми: %s $', sumFormat(netMoney))))

            local elapsed = 0
            if CYCLE.startTime and CYCLE.startTime > 0 then
                elapsed = math.max(0, os.time() - CYCLE.startTime)
            end
            local perHour = 0
            if elapsed >= 5 then perHour = math.floor(netMoney / (elapsed / 3600)) end
            imgui.TextColored(imgui.ImVec4(0.98, 0.82, 0.35, 1.0), '%s',
                hudSafeText(string.format('В час: %s $', sumFormat(perHour))))

            imgui.TextColored(imgui.ImVec4(0.75, 0.75, 0.85, 1.0), '%s',
                hudSafeText(string.format('Время: %02d:%02d:%02d',
                    math.floor(elapsed / 3600),
                    math.floor((elapsed % 3600) / 60),
                    elapsed % 60)))

            imgui.TextColored(imgui.ImVec4(1.0, 0.85, 0.30, 1.0), '%s',
                hudSafeText(string.format('AZ: +%d / -%d (баланс %d)',
                    tonumber(intStats.azGained) or 0,
                    tonumber(intStats.azSpent) or 0,
                    tonumber(intStats.zaraz) or 0)))

            local seals = tonumber(intStats.stampSession) or 0
            local sealsAll = tonumber(ini.set.stampAll) or 0
            local casesN = 0
            pcall(function() casesN = tonumber(caseSet(3)) or 0 end)
            imgui.TextColored(imgui.ImVec4(0.95, 0.78, 0.35, 1.0), '%s',
                hudSafeText(string.format('Печать нефтяника: %d / %d', seals, sealsAll)))
            imgui.TextColored(imgui.ImVec4(0.70, 0.85, 1.0, 1.0), '%s',
                hudSafeText(string.format('Кейсы: %d', casesN)))

            if CYCLE.rig then
                imgui.TextColored(imgui.ImVec4(0.75, 0.75, 0.85, 1.0), '%s',
                    hudSafeText(string.format('Вышка: #%d', CYCLE.rig.bizNumber)))
            else
                imgui.TextDisabled('%s', hudSafeText('Вышка: -'))
            end

            if HUD_MOVE.active then
                imgui.TextColored(imgui.ImVec4(1.0, 0.5, 0.3, 1.0), '%s', hudSafeText('ЛКМ = закрепить'))
            end

        end)
        if began then imgui.End() end
        if styles > 0 then imgui.PopStyleVar(styles) end
        if colors > 0 then imgui.PopStyleColor(colors) end
        if not ok and err ~= lastHudError then
            print('[NexaOilBot] HUD: ' .. tostring(err))
        end
        lastHudError = err
    end
)

imgui.OnInitialize(function()
    pcall(function() imgui.GetIO().IniFilename = nil end)
    pcall(TI.initFont)
end)

function ico(name)
    return TI.glyph(name)
end

function imgui.ColoredButton(text, hex, trans, size)
    hex = tostring(hex or "F94242")
    if #hex < 6 then hex = "F94242" end
    local r = tonumber("0x" .. hex:sub(1, 2)) or 249
    local g = tonumber("0x" .. hex:sub(3, 4)) or 66
    local b = tonumber("0x" .. hex:sub(5, 6)) or 66
    local a = (tonumber(trans) and tonumber(trans) < 101 and tonumber(trans) > 0) and tonumber(trans) or 60
    imgui.PushStyleColor(imgui.Col.Button, imgui.ImVec4(r/255, g/255, b/255, a/100))
    imgui.PushStyleColor(imgui.Col.ButtonHovered, imgui.ImVec4(r/255, g/255, b/255, math.min(1, a/100 + 0.2)))
    imgui.PushStyleColor(imgui.Col.ButtonActive, imgui.ImVec4(r/255, g/255, b/255, 1.0))
    local btn = imgui.Button(text, size)
    imgui.PopStyleColor(3)
    return btn
end

function imgui.CenterText(text)
    local width = imgui.GetWindowWidth()
    local calc = imgui.CalcTextSize(text)
    imgui.SetCursorPosX(width / 2 - calc.x / 2)
    imgui.TextUnformatted(text)
end

C = {
    accent  = imgui.ImVec4(0.98, 0.39, 0.31, 1.00),
    accentD = imgui.ImVec4(0.80, 0.30, 0.24, 1.00),
    green   = imgui.ImVec4(0.30, 0.78, 0.40, 1.00),
    dim     = imgui.ImVec4(0.74, 0.76, 0.80, 1.00),
    gold    = imgui.ImVec4(1.00, 0.84, 0.30, 1.00),
    snow    = imgui.ImVec4(0.65, 0.91, 1.00, 1.00),
}

function isNewYearTheme()
    return (tonumber(ini.set.uiTheme) or 0) == 1
end

function applyThemeColors()
    if isNewYearTheme() then
        C.accent  = imgui.ImVec4(0.55, 0.78, 0.90, 1.00)
        C.accentD = imgui.ImVec4(0.38, 0.62, 0.75, 1.00)
        C.green   = imgui.ImVec4(0.42, 0.72, 0.58, 1.00)
        C.dim     = imgui.ImVec4(0.74, 0.79, 0.84, 1.00)
        C.gold    = imgui.ImVec4(0.88, 0.75, 0.48, 1.00)
        C.snow    = imgui.ImVec4(0.72, 0.84, 0.90, 1.00)
    else
        C.accent  = imgui.ImVec4(0.98, 0.39, 0.31, 1.00)
        C.accentD = imgui.ImVec4(0.80, 0.30, 0.24, 1.00)
        C.green   = imgui.ImVec4(0.30, 0.78, 0.40, 1.00)
        C.dim     = imgui.ImVec4(0.74, 0.76, 0.80, 1.00)
        C.gold    = imgui.ImVec4(1.00, 0.84, 0.30, 1.00)
        C.snow    = imgui.ImVec4(0.65, 0.91, 1.00, 1.00)
    end
end

applyThemeColors()

local SNOW = {
    flakes = {},
    count = 42,
    color = 0xFFA6E7FF,
    lastT = 0,
    glyph = '',
    inited = false,
}

function SNOW.rand(a, b)
    return a + (b - a) * math.random()
end

function SNOW.spawnOne(fromTop)
    local sx, sy = getScreenResolution()
    return {
        x = SNOW.rand(0, sx),
        y = fromTop and SNOW.rand(-80, -10) or SNOW.rand(0, sy),
        speed = SNOW.rand(22, 65),
        drift = SNOW.rand(-18, 18),
        size = SNOW.rand(10, 20),
        rot = SNOW.rand(0, 360),
        rotSpeed = SNOW.rand(-55, 55),
        alpha = SNOW.rand(0.25, 0.95),
        wobble = SNOW.rand(0.6, 2.2),
        phase = SNOW.rand(0, 6.28),
    }
end

function SNOW.init()
    SNOW.flakes = {}
    math.randomseed(os.time() % 100000)
    for i = 1, SNOW.count do
        SNOW.flakes[i] = SNOW.spawnOne(false)
    end
    SNOW.lastT = os.clock()
    SNOW.inited = true
    local g = ''
    if TI and TI.glyph then
        g = TI.glyph('snowflake')
        if g == '' then g = TI.glyph('snow') end
    end
    SNOW.glyph = g
end

function SNOW.col(a)
    local ok, u32 = pcall(function()
        return imgui.ColorConvertFloat4ToU32(imgui.ImVec4(0.65, 0.91, 1.0, clamp(a, 0, 1)))
    end)
    if ok and u32 then return u32 end
    local alpha = math.floor(clamp(a, 0, 1) * 255)
    return bit.bor(bit.lshift(alpha, 24), 0x00FFE7A6)
end

function SNOW.drawShape(dl, cx, cy, r, col)
    local ok = pcall(function()
        for i = 0, 5 do
            local a = math.rad(i * 60)
            local x2 = cx + math.cos(a) * r
            local y2 = cy + math.sin(a) * r
            dl:AddLine(imgui.ImVec2(cx, cy), imgui.ImVec2(x2, y2), col, 1.4)
            local mx = cx + math.cos(a) * r * 0.55
            local my = cy + math.sin(a) * r * 0.55
            local p = a + math.rad(35)
            local q = a - math.rad(35)
            local br = r * 0.28
            dl:AddLine(imgui.ImVec2(mx, my), imgui.ImVec2(mx + math.cos(p) * br, my + math.sin(p) * br), col, 1.1)
            dl:AddLine(imgui.ImVec2(mx, my), imgui.ImVec2(mx + math.cos(q) * br, my + math.sin(q) * br), col, 1.1)
        end
        dl:AddCircleFilled(imgui.ImVec2(cx, cy), math.max(1.2, r * 0.12), col, 8)
    end)
    return ok
end

function SNOW.draw()
    if not isNewYearTheme() then return end
    if not (bool and bool.WinState and bool.WinState[0]) then return end
    if not SNOW.inited or #SNOW.flakes == 0 then SNOW.init() end

    local now = os.clock()
    local dt = now - (SNOW.lastT or now)
    if dt < 0 or dt > 0.1 then dt = 0.016 end
    SNOW.lastT = now

    local sx, sy = getScreenResolution()
    local okDL, dl = pcall(function()
        return imgui.GetForegroundDrawList()
    end)
    if not okDL or not dl then return end

    if (not SNOW.glyph or SNOW.glyph == '') and TI and TI.glyph then
        SNOW.glyph = TI.glyph('snowflake')
        if SNOW.glyph == '' then SNOW.glyph = TI.glyph('snow') end
    end

    for i = 1, #SNOW.flakes do
        local f = SNOW.flakes[i]

        f.phase = f.phase + dt * f.wobble
        f.x = f.x + (f.drift + math.sin(f.phase) * 10) * dt
        f.y = f.y + f.speed * dt
        f.rot = (f.rot or 0) + (f.rotSpeed or 0) * dt

        if f.y > sy + 20 or f.x < -30 or f.x > sx + 30 then
            SNOW.flakes[i] = SNOW.spawnOne(true)
            f = SNOW.flakes[i]
        end

        local color = SNOW.col(f.alpha * 0.85)
        SNOW.drawShape(dl, f.x, f.y, f.size * 0.5, color)
        if SNOW.glyph and SNOW.glyph ~= '' and f.size >= 15 then
            pcall(function()
                dl:AddText(imgui.ImVec2(f.x - 5, f.y - 5), color, SNOW.glyph)
            end)
        end
    end
end

UIFX = UIFX or { ripples = {}, hover = {}, act = {}, wav = {}, lastSnd = 0, tabT = -10, lastTab = nil }
UIFX.soundBool = UIFX.soundBool or imgui.new.bool(ini.set.uiSounds ~= false)
UIFX.volInt    = UIFX.volInt    or imgui.new.int(tonumber(ini.set.uiSoundVol) or 60)

pcall(ffi.cdef, 'int __stdcall PlaySoundA(const char*, void*, unsigned long);')

local function le(n, bytes)
    local t = {}
    for i = 1, bytes do t[i] = string.char(n % 256); n = math.floor(n / 256) end
    return table.concat(t)
end

function UIFX.makeWav(f1, f2, ms, vol)
    local rate = 22050
    local n = math.floor(rate * ms / 1000)
    local data = {}
    local phase = 0
    for i = 0, n - 1 do
        local k = i / n
        local f = f1 + (f2 - f1) * k
        phase = phase + 2 * math.pi * f / rate
        local env = math.min(1, i / 40) * (1 - k) ^ 2
        local v = math.floor(math.sin(phase) * env * vol * 32000)
        if v < 0 then v = v + 65536 end
        data[#data + 1] = le(v, 2)
    end
    local pcm = table.concat(data)
    return 'RIFF' .. le(36 + #pcm, 4) .. 'WAVEfmt ' .. le(16, 4) .. le(1, 2) .. le(1, 2)
        .. le(rate, 4) .. le(rate * 2, 4) .. le(2, 2) .. le(16, 2) .. 'data' .. le(#pcm, 4) .. pcm
end

function UIFX.play(kind)
    if ini.set.uiSounds == false then return end
    local vol = (tonumber(ini.set.uiSoundVol) or 60) / 100
    if vol <= 0 then return end
    local now = os.clock()
    if now - UIFX.lastSnd < 0.05 then return end
    UIFX.lastSnd = now
    pcall(function()
        local key = tostring(kind) .. ':' .. tostring(math.floor(vol * 100))
        local wav = UIFX.wav[key]
        if not wav then
            if kind == 'tab' then wav = UIFX.makeWav(700, 1300, 70, vol * 0.5)
            else wav = UIFX.makeWav(1600, 1000, 45, vol * 0.5) end
            UIFX.wav[key] = wav
        end
        if not UIFX.lib then UIFX.lib = ffi.load('winmm') end
        UIFX.lib.PlaySoundA(wav, nil, 7)
    end)
end

function UIFX.lerp(a, b, t) return a + (b - a) * t end

function UIFX.dt()
    local d = imgui.GetIO().DeltaTime
    if not d or d <= 0 or d > 0.1 then d = 0.016 end
    return d
end

function UIFX.afterItem(id, kind)
    local dl = imgui.GetWindowDrawList()
    local mn, mx = imgui.GetItemRectMin(), imgui.GetItemRectMax()
    if imgui.IsItemClicked(0) then
        local mp = imgui.GetIO().MousePos
        UIFX.ripples[#UIFX.ripples + 1] = { id = id, x = mp.x, y = mp.y, t = os.clock() }
        UIFX.play(kind or 'click')
    end
    if imgui.IsItemActive() then
        dl:AddRectFilled(mn, mx, 0x30000000, 7.0)
    end
    local now = os.clock()
    local maxR = math.max(mx.x - mn.x, mx.y - mn.y) * 0.9
    dl:PushClipRect(mn, mx, true)
    for i = #UIFX.ripples, 1, -1 do
        local r = UIFX.ripples[i]
        local p = (now - r.t) / 0.45
        if p >= 1 then
            table.remove(UIFX.ripples, i)
        elseif r.id == id then
            local e = 1 - (1 - p) ^ 3
            local a = math.floor(0x48 * (1 - p))
            dl:AddCircleFilled(imgui.ImVec2(r.x, r.y), maxR * e, a * 0x1000000 + 0xFFFFFF, 32)
        end
    end
    dl:PopClipRect()
end

function UIFX.genericClick()
    pcall(function()
        if imgui.IsMouseClicked(0) and imgui.IsAnyItemHovered() and imgui.IsWindowHovered(1) then
            UIFX.play('click')
        end
    end)
end

function UIFX.tabAlpha()
    if UIFX.lastTab ~= curTab then
        if UIFX.lastTab ~= nil then UIFX.tabT = os.clock() end
        UIFX.lastTab = curTab
    end
    local p = math.min(1, (os.clock() - UIFX.tabT) / 0.18)
    return 1 - (1 - p) ^ 2
end

function tiButton(icon, label, size, id, active)
    local sx = (size and tonumber(size.x)) or 100
    local sy = (size and tonumber(size.y)) or 30
    local g = TI.glyph(icon) or ''
    local caption = tostring(label or '')
    if g ~= '' then
        caption = g .. '  ' .. caption
    end
    if active then
        imgui.PushStyleColor(imgui.Col.Button, C.accent)
        imgui.PushStyleColor(imgui.Col.ButtonHovered, C.accent)
        imgui.PushStyleColor(imgui.Col.ButtonActive, C.accent)
    end
    local pressed = imgui.Button(caption .. '##ti' .. tostring(id), imgui.ImVec2(sx, sy))
    UIFX.afterItem('ti' .. tostring(id), 'click')
    if active then imgui.PopStyleColor(3) end
    return pressed
end

function pushTheme(transparentWindow)
    applyThemeColors()

    local c, v = imgui.Col, imgui.ImVec4
    local transparentGlass = transparentWindow
        and NEXA_GLASS and NEXA_GLASS.enabled and NEXA_GLASS.enabled[0] == true
        and NEXA_GLASS.panel ~= nil
    local list = {
        {c.WindowBg,         transparentGlass and v(0.09, 0.09, 0.10, 0.0) or v(0.09, 0.09, 0.10, 0.98)},
        {c.ChildBg,          v(0.12, 0.12, 0.14, 1.00)},
        {c.Border,           v(0.22, 0.22, 0.25, 1.00)},
        {c.Text,             v(0.92, 0.92, 0.93, 1.00)},
        {c.TextDisabled,     C.dim},
        {c.FrameBg,          v(0.17, 0.17, 0.19, 1.00)},
        {c.FrameBgHovered,   v(0.21, 0.21, 0.24, 1.00)},
        {c.FrameBgActive,    v(0.25, 0.25, 0.28, 1.00)},
        {c.CheckMark,        C.accent},
        {c.Button,           v(0.18, 0.18, 0.21, 1.00)},
        {c.ButtonHovered,    v(0.24, 0.24, 0.28, 1.00)},
        {c.ButtonActive,     v(0.30, 0.30, 0.34, 1.00)},
        {c.Separator,        v(0.22, 0.22, 0.25, 1.00)},
        {c.PlotHistogram,    C.accent},
        {c.ScrollbarBg,      v(0.00, 0.00, 0.00, 0.00)},
        {c.ScrollbarGrab,    v(0.26, 0.26, 0.30, 1.00)},
    }

    for _, e in ipairs(list) do
        imgui.PushStyleColor(e[1], e[2])
    end

    imgui.PushStyleVarFloat(imgui.StyleVar.WindowRounding, 11.0)
    imgui.PushStyleVarFloat(imgui.StyleVar.ChildRounding, 8.0)
    imgui.PushStyleVarFloat(imgui.StyleVar.FrameRounding, 7.0)
    imgui.PushStyleVarFloat(imgui.StyleVar.WindowBorderSize, transparentGlass and 0.0 or 1.0)
    imgui.PushStyleVarVec2(imgui.StyleVar.WindowPadding, imgui.ImVec2(18, 16))
    imgui.PushStyleVarVec2(imgui.StyleVar.ItemSpacing, imgui.ImVec2(10, 9))
    imgui.PushStyleVarVec2(imgui.StyleVar.FramePadding, imgui.ImVec2(11, 7))

    return #list, 7
end

function card(id, h, fn)
    local noScroll = imgui.WindowFlags.NoScrollbar
        + imgui.WindowFlags.NoScrollWithMouse

    local nexaGlass = NEXA_GLASS and NEXA_GLASS.isActive and NEXA_GLASS.isActive()
    if nexaGlass then
        local t = NEXA_GLASS.tint
        local cr = math.max(0, math.min(1, (tonumber(t[0]) or 0.58) * 0.30))
        local cg = math.max(0, math.min(1, (tonumber(t[1]) or 0.66) * 0.30))
        local cb = math.max(0, math.min(1, (tonumber(t[2]) or 0.86) * 0.30))
        imgui.PushStyleColor(imgui.Col.ChildBg, imgui.ImVec4(cr, cg, cb, NEXA_GLASS.cardAlpha[0]))
        imgui.PushStyleColor(imgui.Col.Border, imgui.ImVec4(0.55, 0.62, 0.72, 0.45))
    end
    imgui.BeginChild(id, imgui.ImVec2(0, h), true, noScroll)
    if nexaGlass then imgui.PopStyleColor(2) end

    local ok, err = pcall(fn)
    imgui.EndChild()

    if not ok then
        print('[NexaOilBot] ui: ' .. tostring(err))
    end
end

function cardTitle(text)
    imgui.TextColored(C.accent, '%s', u8(text))
    imgui.Separator()
end

OilBar = { rig = {} }

function OilBar.bezier(t)
    if t <= 0 then return 0 end
    if t >= 1 then return 1 end
    local function B(k, a, b) return 3 * (1 - k) ^ 2 * k * a + 3 * (1 - k) * k * k * b + k ^ 3 end
    local lo, hi = 0, 1
    for _ = 1, 24 do
        local mid = (lo + hi) / 2
        if B(mid, 0.3, 0.2) < t then lo = mid else hi = mid end
    end
    return B((lo + hi) / 2, 0.7, 1.0)
end

function OilBar.step(id, frac)
    local st = OilBar.rig[id]
    if not st then
        st = { cur = frac, from = frac, to = frac, t0 = 0 }
        OilBar.rig[id] = st
    end
    if math.abs(frac - st.to) > 1e-6 then
        st.from, st.to, st.t0 = st.cur, frac, os.clock()
    end
    local k = OilBar.bezier(math.min((os.clock() - st.t0) / 0.5, 1))
    st.cur = st.from + (st.to - st.from) * k
    return st.cur
end

function OilBar.drawBar(id, frac, width, height)
    frac = clamp(tonumber(frac) or 0, 0, 1)
    local anim = OilBar.step(id, frac)
    width = tonumber(width) or 120
    height = tonumber(height) or 22
    imgui.PushStyleColor(imgui.Col.FrameBg, imgui.ImVec4(0.78, 0.82, 0.86, 0.40))
    imgui.PushStyleColor(imgui.Col.FrameBgHovered, imgui.ImVec4(0.78, 0.82, 0.86, 0.40))
    imgui.PushStyleColor(imgui.Col.FrameBgActive, imgui.ImVec4(0.78, 0.82, 0.86, 0.40))
    imgui.PushStyleColor(imgui.Col.PlotHistogram, imgui.ImVec4(0.05, 0.05, 0.05, 1.00))
    imgui.PushStyleColor(imgui.Col.Text, imgui.ImVec4(0.95, 0.95, 0.95, 1.00))
    imgui.PushStyleVarFloat(imgui.StyleVar.FrameRounding, 5.0)
    local label = (anim >= 0.01) and string.format('%.0f%%', anim * 100) or ''
    imgui.ProgressBar(anim, imgui.ImVec2(width, height), label)
    imgui.PopStyleVar(1)
    imgui.PopStyleColor(5)
end

local OILBOT_LOGO_PATH = getWorkingDirectory() .. '\\resource\\NexaOilBot\\img\\oilbot.png'
local OILBOT_LOGO_CANDIDATES = {
    getWorkingDirectory() .. '\\resource\\NexaOilBot\\img\\oilbot.png',
    getWorkingDirectory() .. '\\resource\\NexaOilBot\\oilbot.png',
    getWorkingDirectory() .. '\\resource\\NexaOilBot\\img\\logo.png',
    getWorkingDirectory() .. '\\resource\\NexaOilBot\\logo.png',
    getWorkingDirectory() .. '\\resource\\NexaOilBot\\img\\NexaOilBot.png',
}

local PROFILE_AVATAR_URL  = 'https://raw.githubusercontent.com/ScriptRoblox-ay9/NexaProject/main/moonloader/IMG_31f502d8-63df-4ff6-8cd3-dd8efe1dd87b.png'
local PROFILE_AVATAR_DIR  = getWorkingDirectory() .. '\\resource\\NexaOilBot\\img\\'
local PROFILE_AVATAR_PATH = PROFILE_AVATAR_DIR .. 'IMG_31f502d8-63df-4ff6-8cd3-dd8efe1dd87b.png'
local PROFILE_AVATAR_CUSTOM = {
    PROFILE_AVATAR_DIR .. 'avatar.png',
    PROFILE_AVATAR_DIR .. 'avatar.jpg',
    PROFILE_AVATAR_DIR .. 'avatar.jpeg',
    PROFILE_AVATAR_DIR .. 'avatar.webp',
}
local PROFILE_AVATAR_TEX  = nil
local PROFILE_AVATAR_TRIED = false
local PROFILE_AVATAR_DL   = false
local PROFILE_AVATAR_SOURCE = nil

local PROFILE_BANNER_PATH = PROFILE_AVATAR_DIR .. 'banner.png'
local PROFILE_BANNER_TEX  = nil
local PROFILE_BANNER_TRIED = false

local OILBOT_LOGO_TEX = nil
local OILBOT_LOGO_NEXT_TRY = 0
local OILBOT_LOGO_LAST_ERR = nil

local function ensureOilbotImgDir()
    local base = getWorkingDirectory() .. '\\resource'
    if type(doesDirectoryExist) == 'function' and type(createDirectory) == 'function' then
        if not doesDirectoryExist(base) then pcall(createDirectory, base) end
        if not doesDirectoryExist(base .. '\\NexaOilBot') then pcall(createDirectory, base .. '\\NexaOilBot') end
        if not doesDirectoryExist(base .. '\\NexaOilBot\\img') then pcall(createDirectory, base .. '\\NexaOilBot\\img') end
    end
end

function getOilbotLogo()
    if OILBOT_LOGO_TEX then return OILBOT_LOGO_TEX end
    if not (imgui and imgui.CreateTextureFromFile) then return nil end
    local now = os.clock()
    if now < (OILBOT_LOGO_NEXT_TRY or 0) then return nil end
    OILBOT_LOGO_NEXT_TRY = now + 1.5
    pcall(ensureOilbotImgDir)
    local paths = {}
    for _, p in ipairs(OILBOT_LOGO_CANDIDATES or {}) do paths[#paths + 1] = p end
    paths[#paths + 1] = OILBOT_LOGO_PATH
    local seen = {}
    for _, path in ipairs(paths) do
        if path and not seen[path] then
            seen[path] = true
            if type(doesFileExist) == 'function' and doesFileExist(path) then
                local ok, tex = pcall(function()
                    return imgui.CreateTextureFromFile(path)
                end)
                if ok and tex and tex ~= false and tex ~= 0 then
                    OILBOT_LOGO_TEX = tex
                    OILBOT_LOGO_PATH = path
                    OILBOT_LOGO_LAST_ERR = nil
                    print('[NexaOilBot] logo loaded: ' .. tostring(path))
                    return OILBOT_LOGO_TEX
                end
                OILBOT_LOGO_LAST_ERR = 'CreateTexture failed: ' .. tostring(tex)
            end
        end
    end
    if not OILBOT_LOGO_LAST_ERR then
        OILBOT_LOGO_LAST_ERR = 'file missing (expected resource\\NexaOilBot\\img\\oilbot.png)'
    end
    return nil
end

local function ensureProfileAvatarDir()
    local base = getWorkingDirectory() .. '\\resource'
    if type(doesDirectoryExist) == 'function' and type(createDirectory) == 'function' then
        if not doesDirectoryExist(base) then pcall(createDirectory, base) end
        if not doesDirectoryExist(base .. '\\NexaOilBot') then pcall(createDirectory, base .. '\\NexaOilBot') end
        if not doesDirectoryExist(PROFILE_AVATAR_DIR) then pcall(createDirectory, PROFILE_AVATAR_DIR) end
    end
end

local function loadProfileAvatarFromPath(path)
    if type(doesFileExist) ~= 'function' or not path or not doesFileExist(path) then return nil end
    if not (imgui and imgui.CreateTextureFromFile) then return nil end
    local ok, tex = pcall(function()
        return imgui.CreateTextureFromFile(path)
    end)
    if ok and tex and tex ~= false and tex ~= 0 then
        PROFILE_AVATAR_TEX = tex
        PROFILE_AVATAR_SOURCE = path
        return PROFILE_AVATAR_TEX
    end
    return nil
end

local function loadProfileAvatar()
    if PROFILE_AVATAR_TEX then return PROFILE_AVATAR_TEX end
    for _, path in ipairs(PROFILE_AVATAR_CUSTOM) do
        if loadProfileAvatarFromPath(path) then return PROFILE_AVATAR_TEX end
    end
    return loadProfileAvatarFromPath(PROFILE_AVATAR_PATH)
end

function reloadProfileAvatar()
    PROFILE_AVATAR_TEX = nil
    PROFILE_AVATAR_SOURCE = nil
    PROFILE_AVATAR_TRIED = false
    ensureProfileAvatarDir()
    if loadProfileAvatar() then
        msg('{32CD32}Аватар обновлён')
        return true
    end
    msg('{FFD700}Положи файл avatar.png в resource\\NexaOilBot\\img\\')
    return false
end

function requestProfileAvatar()
    if PROFILE_AVATAR_TEX or PROFILE_AVATAR_DL then return end
    if PROFILE_AVATAR_TRIED and not PROFILE_AVATAR_DL then
        loadProfileAvatar()
        return
    end
    PROFILE_AVATAR_TRIED = true
    ensureProfileAvatarDir()
    if loadProfileAvatar() then return end
    if type(downloadUrlToFile) ~= 'function' then return end
    PROFILE_AVATAR_DL = true
    downloadUrlToFile(PROFILE_AVATAR_URL, PROFILE_AVATAR_PATH, function(_, status)
        PROFILE_AVATAR_DL = false
        if status == 3 or status == 6 or status == true then
            loadProfileAvatar()
        end
    end)
end

local function loadProfileBanner()
    if PROFILE_BANNER_TEX then return PROFILE_BANNER_TEX end
    if PROFILE_BANNER_TRIED then return nil end
    PROFILE_BANNER_TRIED = true
    ensureProfileAvatarDir()
    if type(doesFileExist) ~= 'function' or not doesFileExist(PROFILE_BANNER_PATH) then return nil end
    if not (imgui and imgui.CreateTextureFromFile) then return nil end
    local ok, tex = pcall(function()
        return imgui.CreateTextureFromFile(PROFILE_BANNER_PATH)
    end)
    if ok and tex and tex ~= false and tex ~= 0 then
        PROFILE_BANNER_TEX = tex
    end
    return PROFILE_BANNER_TEX
end

function reloadProfileBanner()
    PROFILE_BANNER_TEX = nil
    PROFILE_BANNER_TRIED = false
    if loadProfileBanner() then
        msg('{32CD32}Баннер профиля обновлён')
        return true
    end
    msg('{FFD700}Положи файл banner.png в resource\\NexaOilBot\\img\\')
    return false
end

local function getProfileNickname()
    if type(sampGetPlayerIdByCharHandle) == 'function'
        and type(sampGetPlayerNickname) == 'function'
        and PLAYER_PED
    then
        local ok, found, id = pcall(sampGetPlayerIdByCharHandle, PLAYER_PED)
        if ok and found and id then
            local ok2, nick = pcall(sampGetPlayerNickname, id)
            if ok2 and type(nick) == 'string' and #nick > 0 then return nick end
        end
    end
    return 'Player'
end

local function formatTillTs(ts)
    ts = tonumber(ts)
    if not ts then return '--.-- --:--' end
    return os.date('%d.%m %H:%M', ts)
end

local function formatRemainingLicense(ts)
    ts = tonumber(ts)
    if not ts then return 'нет срока' end
    local left = ts - os.time()
    if left <= 0 then return 'истекла' end
    local d = math.floor(left / 86400)
    local h = math.floor((left % 86400) / 3600)
    local m = math.floor((left % 3600) / 60)
    if d > 0 then
        return string.format('%d д %02d ч %02d м', d, h, m)
    end
    return string.format('%02d ч %02d м', h, m)
end

local PROFILE_POPUP_ID = '##nexa_profile_popup'

local function drawProfilePopup()
    local io = imgui.GetIO()
    local W, H = 360, 420
    local ROUND = 14.0
    local ALL_CORNERS = (imgui.DrawCornerFlags and imgui.DrawCornerFlags.All) or 15

    imgui.SetNextWindowPos(imgui.ImVec2(io.DisplaySize.x * 0.5, io.DisplaySize.y * 0.5),
        imgui.Cond.Appearing, imgui.ImVec2(0.5, 0.5))
    imgui.SetNextWindowSize(imgui.ImVec2(W, H), imgui.Cond.Always)
    imgui.PushStyleVarFloat(imgui.StyleVar.WindowRounding, ROUND)
    pcall(function() imgui.PushStyleVarFloat(imgui.StyleVar.PopupRounding, ROUND) end)
    imgui.PushStyleVarVec2(imgui.StyleVar.WindowPadding, imgui.ImVec2(0, 0))
    imgui.PushStyleVarFloat(imgui.StyleVar.WindowBorderSize, 0.0)
    imgui.PushStyleColor(imgui.Col.PopupBg, imgui.ImVec4(0.055, 0.06, 0.075, 0.98))

    if imgui.BeginPopup(PROFILE_POPUP_ID) then
        pcall(function()
            local dl = imgui.GetWindowDrawList()
            local pos = imgui.GetWindowPos()
            local size = imgui.GetWindowSize()
            local panelMax = imgui.ImVec2(pos.x + size.x, pos.y + size.y)
            local exp = LICENSE and LICENSE.expires_at and tonumber(LICENSE.expires_at) or nil
            local active = LICENSE and LICENSE.active
            local now = os.time()
            local startTs = (exp and (exp - 90 * 24 * 3600)) or nil
            local leftSec = exp and math.max(0, exp - now) or 0

            local function colU32(r, g, b, a)
                return imgui.ColorConvertFloat4ToU32(imgui.ImVec4(r/255, g/255, b/255, (a or 255)/255))
            end
            dl:AddRectFilled(pos, panelMax, colU32(14, 16, 22, 250), ROUND, ALL_CORNERS)
            local banner = PROFILE_BANNER_TEX or loadProfileBanner()
            if banner then
                pcall(function()
                    dl:AddImage(banner,
                        imgui.ImVec2(pos.x + 16, pos.y + 14),
                        imgui.ImVec2(pos.x + 150, pos.y + 52),
                        imgui.ImVec2(0, 0), imgui.ImVec2(1, 1),
                        colU32(255, 255, 255, 240))
                end)
            end
            local closeSize = 24
            local closeMargin = 14
            imgui.SetCursorPos(imgui.ImVec2(size.x - closeMargin - closeSize, closeMargin))
            local closeClicked = imgui.InvisibleButton('##prof_close', imgui.ImVec2(closeSize, closeSize))
            local cmin = imgui.GetItemRectMin()
            local cmax = imgui.GetItemRectMax()
            local chov = imgui.IsItemHovered()
            dl:AddRectFilled(cmin, cmax, chov and colU32(120, 45, 55, 220) or colU32(255, 255, 255, 12), 6)
            dl:AddLine(imgui.ImVec2(cmin.x + 7, cmin.y + 7), imgui.ImVec2(cmax.x - 7, cmax.y - 7), colU32(230, 234, 242, 255), 1.4)
            dl:AddLine(imgui.ImVec2(cmax.x - 7, cmin.y + 7), imgui.ImVec2(cmin.x + 7, cmax.y - 7), colU32(230, 234, 242, 255), 1.4)
            if closeClicked then imgui.CloseCurrentPopup() end
            dl:AddLine(
                imgui.ImVec2(pos.x + 16, pos.y + 62),
                imgui.ImVec2(panelMax.x - 16, pos.y + 62),
                colU32(255, 255, 255, 18), 0.5)
            local avatarR = 36
            local avatarCenter = imgui.ImVec2(pos.x + size.x * 0.5, pos.y + 110)
            local tex = PROFILE_AVATAR_TEX or loadProfileAvatar()
            local amin = imgui.ImVec2(avatarCenter.x - avatarR, avatarCenter.y - avatarR)
            local amax = imgui.ImVec2(avatarCenter.x + avatarR, avatarCenter.y + avatarR)
            if tex then
                pcall(function()
                    dl:AddImageRounded(tex, amin, amax, imgui.ImVec2(0, 0), imgui.ImVec2(1, 1), 0xFFFFFFFF, 999.0)
                end)
            else
                dl:AddCircleFilled(avatarCenter, avatarR, colU32(22, 26, 34, 255), 64)
            end
            dl:AddCircle(avatarCenter, avatarR, colU32(70, 78, 95, 255), 64, 2.0)
            imgui.SetCursorScreenPos(amin)
            imgui.InvisibleButton('##profile_avatar_hit', imgui.ImVec2(avatarR * 2, avatarR * 2))
            if imgui.IsItemHovered() and imgui.IsMouseClicked(1) then
                imgui.OpenPopup('##avatar_ctx')
            end
            if imgui.BeginPopup('##avatar_ctx') then
                local g = ''
                if TI and TI.glyph then
                    g = TI.glyph('camera'); if g == '' then g = TI.glyph('photo') end
                end
                if g ~= '' then
                    imgui.TextColored(C.accent, '%s', g)
                    imgui.SameLine(0, 8)
                end
                if imgui.Selectable(u8('Поменять аватарку') .. '##chg_av') then
                    reloadProfileAvatar()
                end
                imgui.EndPopup()
            end
            local title = u8('ПРОФИЛЬ ИГРОКА')
            local tsz = imgui.CalcTextSize(title)
            dl:AddText(imgui.ImVec2(pos.x + (size.x - tsz.x) * 0.5, pos.y + 158),
                colU32(120, 130, 150, 255), title)

            local nick = getProfileNickname()
            local nsz = imgui.CalcTextSize(nick)
            dl:AddText(imgui.ImVec2(pos.x + (size.x - nsz.x) * 0.5, pos.y + 178),
                colU32(245, 247, 252, 255), nick)
            local pillText = u8(active and 'Подписка активна' or 'Подписка не активна')
            local psz = imgui.CalcTextSize(pillText)
            local pw, ph = math.max(150, psz.x + 28), 26
            local px = pos.x + (size.x - pw) * 0.5
            local py = pos.y + 206
            dl:AddRectFilled(imgui.ImVec2(px, py), imgui.ImVec2(px + pw, py + ph),
                active and colU32(55, 105, 200, 255) or colU32(120, 50, 55, 255), 13)
            dl:AddText(imgui.ImVec2(px + (pw - psz.x) * 0.5, py + (ph - psz.y) * 0.5),
                colU32(255, 255, 255, 255), pillText)
            local infoMin = imgui.ImVec2(pos.x + 16, pos.y + 250)
            local infoMax = imgui.ImVec2(panelMax.x - 16, panelMax.y - 16)
            dl:AddRectFilled(infoMin, infoMax, colU32(10, 12, 18, 140), 10)

            local leftX = infoMin.x + 14
            local valueX = infoMax.x - 14
            local rowY = infoMin.y + 12

            dl:AddText(imgui.ImVec2(leftX, rowY), colU32(120, 130, 150, 255), u8('ИНФОРМАЦИЯ О ПОДПИСКЕ'))
            rowY = rowY + 28

            local function infoRow(iconName, label, value, valueCol)
                local g = (TI and TI.glyph and TI.glyph(iconName)) or ''
                if g ~= '' then
                    dl:AddText(imgui.ImVec2(leftX, rowY), colU32(120, 130, 150, 255), g)
                end
                dl:AddText(imgui.ImVec2(leftX + 20, rowY), colU32(120, 130, 150, 255), u8(label))
                local vs = u8(tostring(value or '-'))
                local vw = imgui.CalcTextSize(vs).x
                local vc = valueCol or colU32(240, 243, 250, 255)
                dl:AddText(imgui.ImVec2(valueX - vw, rowY), vc, vs)
                rowY = rowY + 26
            end

            local startTxt = startTs and os.date('%d.%m.%Y', startTs) or '-'
            local endTxt = exp and os.date('%d.%m.%Y', exp) or (active and u8('Бессрочно') or '-')
            local leftTxt = exp and formatRemainingLicense(exp) or (active and u8('Без ограничений') or '-')
            infoRow('calendar', 'Начало подписки', startTxt)
            infoRow('calendar', 'Окончание подписки', endTxt)
            infoRow('clock', 'Осталось времени', leftTxt,
                active and colU32(70, 175, 255, 255) or colU32(160, 100, 105, 255))
            if exp then
                local total = 90 * 24 * 3600
                local frac = math.max(0, math.min(1, leftSec / total))
                local barH = 7
                local barMin = imgui.ImVec2(leftX, rowY + 4)
                local barMax = imgui.ImVec2(valueX, rowY + 4 + barH)
                dl:AddRectFilled(barMin, barMax, colU32(25, 28, 36, 230), barH * 0.5)
                if frac > 0 then
                    local fillW = math.max(barH, (valueX - leftX) * frac)
                    dl:AddRectFilled(barMin, imgui.ImVec2(leftX + fillW, barMax.y),
                        colU32(55, 120, 220, 255), barH * 0.5)
                end
            end
        end)
        imgui.EndPopup()
    end
    imgui.PopStyleColor(1)
    imgui.PopStyleVar(3)
    pcall(function() imgui.PopStyleVar(1) end)
end

local function drawSidebarProfile(w)
    pcall(requestProfileAvatar)
    local dl = imgui.GetWindowDrawList()
    local cur = imgui.GetCursorScreenPos()
    local zoneH = 56

    local lineCol = imgui.ColorConvertFloat4ToU32(imgui.ImVec4(0.12, 0.13, 0.16, 0.55))
    dl:AddLine(imgui.ImVec2(cur.x, cur.y), imgui.ImVec2(cur.x + w, cur.y), lineCol, 1.0)
    local size = 38
    local ax0 = cur.x + 4
    local ay0 = cur.y + (zoneH - size) * 0.5
    local ax1 = ax0 + size
    local ay1 = ay0 + size

    local tex = PROFILE_AVATAR_TEX or loadProfileAvatar()
    if tex then
        pcall(function()
            dl:AddImageRounded(
                tex,
                imgui.ImVec2(ax0, ay0),
                imgui.ImVec2(ax1, ay1),
                imgui.ImVec2(0, 0), imgui.ImVec2(1, 1),
                0xFFFFFFFF,
                100.0
            )
        end)
    else
        local cx, cy, r = (ax0 + ax1) * 0.5, (ay0 + ay1) * 0.5, size * 0.5
        dl:AddCircleFilled(imgui.ImVec2(cx, cy), r,
            imgui.ColorConvertFloat4ToU32(imgui.ImVec4(0.12, 0.14, 0.18, 1)), 48)
    end

    local nick = getProfileNickname()
    local textCol = imgui.ColorConvertFloat4ToU32(imgui.ImVec4(0.90, 0.92, 0.96, 1))
    local disabledCol = imgui.ColorConvertFloat4ToU32(imgui.ImVec4(0.45, 0.48, 0.55, 1))

    local tx = ax1 + 10
    dl:AddText(imgui.ImVec2(tx, cur.y + 12), textCol, nick)
    dl:AddText(imgui.ImVec2(tx, cur.y + 30), disabledCol, u8('Открыть профиль'))
    imgui.SetCursorScreenPos(imgui.ImVec2(cur.x, cur.y))
    if imgui.InvisibleButton('##profile_hover', imgui.ImVec2(w, zoneH)) then
        imgui.OpenPopup(PROFILE_POPUP_ID)
    end
    if imgui.IsItemHovered() then
        dl:AddRectFilled(imgui.ImVec2(cur.x, cur.y + 2), imgui.ImVec2(cur.x + w, cur.y + zoneH),
            imgui.ColorConvertFloat4ToU32(imgui.ImVec4(1, 1, 1, 0.05)), 8)
    end
    drawProfilePopup()
end

function kv(key, val, col)
    local ok = pcall(function()
        local k = u8(tostring(key or ''))
        local s = u8(tostring(val ~= nil and val or '-'))
        imgui.TextColored(C.dim, '%s', k)
        local kw = imgui.CalcTextSize(k).x
        local avail = imgui.GetContentRegionAvail().x
        if kw + 12 + imgui.CalcTextSize(s).x > avail then
            imgui.Indent(12)
            if col then imgui.TextColored(col, '%s', s) else imgui.TextUnformatted(s) end
            imgui.Unindent(12)
        else
            imgui.SameLine(0, 8)
            if col then imgui.TextColored(col, '%s', s) else imgui.TextUnformatted(s) end
        end
    end)
end

function statKV(iconName, key, val, col)
    local ok = pcall(function()
        local glyph = TI and TI.glyph and TI.glyph(iconName) or ''
        if glyph and glyph ~= '' then
            imgui.TextColored(C.accent, '%s', glyph)
            imgui.SameLine(0, 7)
        end
        kv(key, val, col)
    end)
    if not ok then kv(key, val, col) end
end

local TABS = {
    { id = 1, icon = 'map-pin',     label = u8'Вышки' },
    { id = 2, icon = 'chart-bar',   label = u8'Статистика' },
    { id = 3, icon = 'settings',    label = u8'Настройки' },
    { id = 4, icon = 'box',         label = u8'Ларцы' },
    { id = 5, icon = 'info-circle', label = u8'Инфо' },
}

function sideTab(t, w)
    if not t then return end
    local active = (curTab == t.id)
    local ok, pressed = pcall(tiButton, t.icon, t.label, imgui.ImVec2(w, 34), 'tab' .. tostring(t.id), active)
    if not ok then
        if active then imgui.PushStyleColor(imgui.Col.Button, C.accent) end
        pressed = imgui.Button((t.label or '?') .. '##tab' .. tostring(t.id), imgui.ImVec2(w, 34))
        if active then imgui.PopStyleColor(1) end
    end
    if pressed then curTab = t.id end
end

local UI_PRELOAD = {
    started = false,
    done = false,
    queue = {},
    idx = 0,
    perTick = 2,
}

function startUiAssetPreload()
    if UI_PRELOAD.started or UI_PRELOAD.done then return end
    UI_PRELOAD.started = true
    UI_PRELOAD.done = false
    UI_PRELOAD.idx = 0
    local q = {}
    q[#q + 1] = function() OILBOT_LOGO_NEXT_TRY = 0; pcall(getOilbotLogo) end
    q[#q + 1] = function()
        pcall(requestProfileAvatar)
        pcall(loadProfileAvatar)
    end
    pcall(ensureChestDir)
    local ids = {}
    for id in pairs(CHEST_IMG_URLS or {}) do
        ids[#ids + 1] = tonumber(id) or id
    end
    table.sort(ids, function(a, b) return tostring(a) < tostring(b) end)
    for _, id in ipairs(ids) do
        local cid = id
        q[#q + 1] = function() pcall(getChestTexture, cid) end
    end
    UI_PRELOAD.queue = q
    print('[NexaOilBot] UI preload queued: ' .. tostring(#q) .. ' jobs')
end

function uiPreloadTick()
    if UI_PRELOAD.done or not UI_PRELOAD.started then return end
    if not (imgui and imgui.CreateTextureFromFile) then return end
    local n = tonumber(UI_PRELOAD.perTick) or 2
    for _ = 1, n do
        UI_PRELOAD.idx = (UI_PRELOAD.idx or 0) + 1
        local fn = UI_PRELOAD.queue[UI_PRELOAD.idx]
        if not fn then
            UI_PRELOAD.done = true
            UI_PRELOAD.queue = {}
            print('[NexaOilBot] UI textures preloaded')
            return
        end
        pcall(fn)
    end
end

imgui.OnFrame(
    function() return UI_PRELOAD.started and not UI_PRELOAD.done end,
    function() pcall(uiPreloadTick) end
)

local SIDE_GROUPS = {
    { label = u8'Управление', ids = { 1, 4, 2 } },
    { label = u8'Прочее',     ids = { 3, 5 } },
}

local function sideFindTab(id)
    for _, t in ipairs(TABS or {}) do
        if t.id == id then return t end
    end
end

local function sideTabButton(t, w)
    local id = 'side_tab' .. tostring(t.id)
    local active = (curTab == t.id)
    local dt = UIFX.dt()
    local g = TI.glyph(t.icon)
    local caption = (g ~= '' and (g .. '   ') or '') .. t.label
    local ac = C.accent
    local h = UIFX.hover[id] or 0
    local a = UIFX.act[id] or (active and 1 or 0)
    local mix = function(x, y) return x + (y - x) * a end
    local col = imgui.ImVec4(mix(1, ac.x * 0.38), mix(1, ac.y * 0.38), mix(1, ac.z * 0.38), mix(0.07 * h, 0.95))
    imgui.PushStyleColor(imgui.Col.Button, col)
    imgui.PushStyleColor(imgui.Col.ButtonHovered, col)
    imgui.PushStyleColor(imgui.Col.ButtonActive, imgui.ImVec4(col.x, col.y, col.z, math.min(1, col.w + 0.06)))
    local tc = 0.78 + 0.22 * math.max(a, h * 0.6)
    imgui.PushStyleColor(imgui.Col.Text, imgui.ImVec4(tc, tc + 0.01, tc + 0.03, 1))
    local aligned = pcall(imgui.PushStyleVarVec2, imgui.StyleVar.ButtonTextAlign, imgui.ImVec2(0.0, 0.5))
    local pressed = imgui.Button(caption .. '##' .. id, imgui.ImVec2(w, 34))
    if aligned then imgui.PopStyleVar(1) end
    imgui.PopStyleColor(4)
    UIFX.afterItem(id, 'tab')
    UIFX.hover[id] = UIFX.lerp(h, imgui.IsItemHovered() and 1 or 0, math.min(1, dt * 14))
    UIFX.act[id] = UIFX.lerp(a, active and 1 or 0, math.min(1, dt * 12))
    if active then
        local p, q = imgui.GetItemRectMin(), imgui.GetItemRectMax()
        UIFX.barX, UIFX.barTY, UIFX.barH = p.x, p.y + 7, q.y - p.y - 14
    end
    return pressed
end

function drawSidebarTabs(w)
    imgui.PushStyleVarVec2(imgui.StyleVar.ItemSpacing, imgui.ImVec2(10, 4))
    for gi, grp in ipairs(SIDE_GROUPS) do
        if gi > 1 then imgui.Dummy(imgui.ImVec2(1, 8)) end
        imgui.SetCursorPosX(imgui.GetCursorPosX() + 6)
        imgui.TextColored(C.dim, '%s', grp.label)
        for _, id in ipairs(grp.ids) do
            local t = sideFindTab(id)
            if t and sideTabButton(t, w) then curTab = t.id end
        end
    end
    imgui.PopStyleVar(1)
    if UIFX.barTY then
        local dt = UIFX.dt()
        if not UIFX.barY or math.abs(UIFX.barY - UIFX.barTY) > 300 then UIFX.barY = UIFX.barTY end
        UIFX.barY = UIFX.lerp(UIFX.barY, UIFX.barTY, math.min(1, dt * 16))
        imgui.GetWindowDrawList():AddRectFilled(
            imgui.ImVec2(UIFX.barX, UIFX.barY), imgui.ImVec2(UIFX.barX + 3, UIFX.barY + UIFX.barH),
            imgui.ColorConvertFloat4ToU32(C.accent), 2.0)
    end
end

function drawRigRow(rig, rowW)
    if not rig then return end
    local id = tonumber(rig.bizNumber) or 0
    local oil = tonumber(rig.liters) or 0
    local maxOil = tonumber(rig.max) or 0
    local frac = maxOil > 0 and clamp(oil / maxOil, 0, 1) or 0
    local hasData = rig.liters ~= nil and maxOil > 0
    local hasRoute = RIG_ROUTES[id] and #RIG_ROUTES[id] >= 2
    local isCurrent = CYCLE.enabled and CYCLE.rig and CYCLE.rig.bizNumber == id

    local rowH = 28
    local gapBtn = 10
    local gapBar = 6
    local gapOil = 2
    local btnW = 52
    local routeW = 34
    rowW = tonumber(rowW) or imgui.GetContentRegionAvail().x
    local oilReserve = 56
    local barW = math.max(48, rowW - btnW - oilReserve - routeW - gapBtn - gapBar - gapOil)

    local y0 = imgui.GetCursorPosY()
    local x0 = imgui.GetCursorPosX()

    if isCurrent then
        imgui.PushStyleColor(imgui.Col.Button, C.accent)
        imgui.PushStyleColor(imgui.Col.ButtonHovered, C.accent)
        imgui.PushStyleColor(imgui.Col.ButtonActive, C.accent)
    end
    local pressed = imgui.Button(
        u8('#' .. tostring(id)) .. '##rig_' .. tostring(id),
        imgui.ImVec2(btnW, rowH)
    )
    UIFX.afterItem('rig' .. tostring(id), 'click')
    if isCurrent then imgui.PopStyleColor(3) end

    if pressed then
        if not LICENSE.active then
            msg('{FF634F}Нужна активная лицензия (/oillic)')
        elseif OWN.menuExit then
            msg('Дождитесь завершения высадки или остановите цикл')
        elseif not isCharInAnyCar(PLAYER_PED) then
            msg('{FF634F}Сядь в дирижабль')
        else
            pcall(prepareDrive)
            CYCLE.water = false
            CYCLE.beginSession()
            if CYCLE.barrelCount >= CYCLE.maxBarrels then
                pcall(CYCLE_GoPier)
            else
                CYCLE.rig = rig
                CYCLE.state = 'to_rig'
                pcall(AP_GoToRig, rig, false)
            end
        end
    end

    imgui.SameLine(0, gapBtn)
    imgui.SetCursorPosY(y0)
    OilBar.drawBar(id, frac, barW, rowH)

    imgui.SameLine(0, 1)
    local oilText = hasData and string.format('%d/%d', oil, maxOil) or '--'
    local oilSize = imgui.CalcTextSize(oilText)
    local oilH = (oilSize and oilSize.y) or 14
    local oilTW = (oilSize and oilSize.x) or 20
    local xOil = imgui.GetCursorPosX()
    imgui.Dummy(imgui.ImVec2(oilReserve, rowH))
    imgui.SetCursorPos(imgui.ImVec2(
        xOil + math.max(0, (oilReserve - oilTW) * 0.5),
        y0 + math.max(0, (rowH - oilH) * 0.5)
    ))
    if hasData then
        imgui.TextUnformatted(oilText)
    else
        imgui.TextDisabled('%s', oilText)
    end

    local xRoute = xOil + oilReserve + gapOil
    local routeText = hasRoute and u8'да' or u8'нет'
    local routeSize = imgui.CalcTextSize(routeText)
    local routeH = (routeSize and routeSize.y) or 14
    imgui.SetCursorPos(imgui.ImVec2(xRoute - 10, y0 + math.max(0, (rowH - routeH) * 0.5)))
    if hasRoute then
        imgui.TextColored(C.green, '%s', routeText)
    else
        imgui.TextDisabled('%s', routeText)
    end

    imgui.SetCursorPos(imgui.ImVec2(x0, y0 + rowH + 15))
end

function drawRigs()
    GPS.sub = 2

    local colFlags = imgui.WindowFlags.NoScrollbar

    if tiButton('refresh', u8'Обновить GPS', imgui.ImVec2(145, 30), 'gps') then
        pcall(requestGPS, true, 'water', false)
    end

    if bool.sortByOil then
        imgui.SameLine()
        if imgui.Checkbox(u8'Сначала больше нефти', bool.sortByOil) then
            GPS.sortByOil = bool.sortByOil[0]
            ini.set.sortByOil = bool.sortByOil[0]
            saveIni()
        end
    end

    imgui.Spacing()
    imgui.TextDisabled(u8'Нажми на номер вышки, чтобы начать цикл. Нужен дирижабль.')
    imgui.Spacing()

    local list = {}
    for _, rig in ipairs(WATER_RIGS) do
        list[#list + 1] = rig
    end

    table.sort(list, function(a, b)
        if GPS.sortByOil then
            local ao = tonumber(a.liters)
            local bo = tonumber(b.liters)
            if ao and not bo then return true end
            if bo and not ao then return false end
            if ao and bo and ao ~= bo then return ao > bo end
        end
        return (a.bizNumber or 0) < (b.bizNumber or 0)
    end)

    if #list == 0 then
        imgui.TextDisabled(u8'Нет данных. Нажми «Обновить GPS».')
        return
    end

    local availW = imgui.GetContentRegionAvail().x
    local sidePad = 16
    local colGap = 8
    local colW = (availW - sidePad * 2 - colGap) / 2
    local rowsPerCol = math.ceil(#list / 2)

    local glass = NEXA_GLASS and NEXA_GLASS.isActive and NEXA_GLASS.isActive() and NEXA_GLASS or nil
    for col = 1, 2 do
        if col == 1 then
            imgui.SetCursorPosX(imgui.GetCursorPosX() + sidePad)
        else
            imgui.SameLine(0, colGap)
        end

        if glass then
            local t = glass.tint
            imgui.PushStyleColor(imgui.Col.ChildBg, imgui.ImVec4(t[0] * 0.3, t[1] * 0.3, t[2] * 0.3, glass.cardAlpha[0]))
            imgui.PushStyleColor(imgui.Col.Border, imgui.ImVec4(0.55, 0.62, 0.72, 0.45))
        end
        imgui.BeginChild(
            '##rig_column_' .. tostring(col),
            imgui.ImVec2(colW, 0),
            glass and true or false,
            colFlags
        )
        if glass then imgui.PopStyleColor(2) end

        local first = (col - 1) * rowsPerCol + 1
        local last = math.min(col * rowsPerCol, #list)

        for i = first, last do
            local rig = list[i]
            if rig then
                drawRigRow(rig, colW - 4)
            end
        end

        imgui.EndChild()
    end
end

function drawStatBar(label, segments, width, height)
    width = tonumber(width) or 280
    height = tonumber(height) or 12
    local total = 0
    for _, s in ipairs(segments or {}) do
        s._v = math.max(0, tonumber(s.v) or 0)
        total = total + s._v
    end

    local dl = imgui.GetWindowDrawList()
    imgui.TextColored(C.dim, '%s', u8(tostring(label or '')))
    imgui.SameLine(0, 10)
    for i, s in ipairs(segments or {}) do
        if i > 1 then
            imgui.SameLine(0, 0)
            imgui.TextDisabled('%s', u8(' · '))
            imgui.SameLine(0, 0)
        end
        local c = s.col or C.dim
        imgui.TextColored(c, '%s', u8(tostring(s.label or '') .. ' ' .. sumFormat(s._v or 0)))
        if i < #segments then imgui.SameLine(0, 0) end
    end

    local p = imgui.GetCursorScreenPos()
    local x0, y0 = p.x, p.y
    local x1, y1 = x0 + width, y0 + height
    local bg = imgui.ColorConvertFloat4ToU32(imgui.ImVec4(0.14, 0.15, 0.18, 1))
    local rounding = height * 0.5
    pcall(function()
        dl:AddRectFilled(imgui.ImVec2(x0, y0), imgui.ImVec2(x1, y1), bg, rounding)
    end)
    if total > 0 then
        local x = x0
        local n = #segments
        for i, s in ipairs(segments) do
            local w = width * (s._v / total)
            if w > 0.5 then
                local col = imgui.ColorConvertFloat4ToU32(s.col or imgui.ImVec4(0.5, 0.5, 0.5, 1))
                local rx0, rx1 = x, x + w
                pcall(function()
                    if n == 1 or (i == 1 and i == n) then
                        dl:AddRectFilled(imgui.ImVec2(rx0, y0), imgui.ImVec2(rx1, y1), col, rounding)
                    elseif i == 1 then
                        dl:AddRectFilled(imgui.ImVec2(rx0, y0), imgui.ImVec2(math.min(rx1, rx0 + rounding), y1), col, rounding)
                        if rx1 > rx0 + rounding then
                            dl:AddRectFilled(imgui.ImVec2(rx0 + rounding - 1, y0), imgui.ImVec2(rx1, y1), col, 0)
                        end
                    elseif i == n then
                        if rx0 < rx1 - rounding then
                            dl:AddRectFilled(imgui.ImVec2(rx0, y0), imgui.ImVec2(rx1 - rounding + 1, y1), col, 0)
                        end
                        dl:AddRectFilled(imgui.ImVec2(math.max(rx0, rx1 - rounding), y0), imgui.ImVec2(rx1, y1), col, rounding)
                    else
                        dl:AddRectFilled(imgui.ImVec2(rx0, y0), imgui.ImVec2(rx1, y1), col, 0)
                    end
                end)
                x = rx1
            end
        end
    end
    imgui.Dummy(imgui.ImVec2(width, height + 6))
end

function drawStatHero(title, value, sub, col)
    imgui.BeginGroup()
    imgui.TextColored(C.dim, '%s', u8(tostring(title or '')))
    imgui.TextColored(col or C.accent, '%s', u8(tostring(value or '0')))
    if sub and sub ~= '' then
        imgui.TextDisabled('%s', u8(tostring(sub)))
    end
    imgui.EndGroup()
end

function drawStats()
    local colIn  = imgui.ImVec4(0.32, 0.82, 0.48, 1.00)
    local colOut = imgui.ImVec4(0.95, 0.38, 0.36, 1.00)
    local colAzIn  = imgui.ImVec4(0.45, 0.78, 1.00, 1.00)
    local colAzOut = imgui.ImVec4(0.98, 0.72, 0.28, 1.00)
    local colNetPos = imgui.ImVec4(0.40, 0.90, 0.55, 1.00)
    local colNetNeg = imgui.ImVec4(0.98, 0.45, 0.40, 1.00)
    local labelCol = imgui.ImVec4(0.82, 0.85, 0.90, 1.00)
    local headCol  = imgui.ImVec4(0.96, 0.97, 0.99, 1.00)
    local neutral  = imgui.ImVec4(0.66, 0.70, 0.76, 1.00)

    local monIn  = math.max(0, tonumber(intStats.zarmon) or 0)
    local monOut = math.max(0, tonumber(intStats.moneySpent) or 0)
    local azIn   = math.max(0, tonumber(intStats.azGained) or 0)
    local azOut  = math.max(0, tonumber(intStats.azSpent) or 0)
    local netS   = monIn - monOut
    local netAzS = azIn - azOut

    local allMon   = math.max(0, tonumber(ini.set.allmon) or 0)
    local allSpend = math.max(0, tonumber(ini.set.moneySpentAll) or 0)
    local allAzIn  = math.max(0, tonumber(ini.set.azGainedAll) or 0)
    local allAzOut = math.max(0, tonumber(ini.set.azSpentAll) or 0)
    local netA     = allMon - allSpend
    local netAzA   = allAzIn - allAzOut

    local stamps = tonumber(intStats.stampSession) or 0
    local stampsAll = tonumber(ini.set.stampAll) or 0
    local casesN = tonumber(caseSet(3)) or 0

    local tableW = math.max(420, imgui.GetContentRegionAvail().x - 6)
    local padX = 10
    local labelW = math.floor(tableW * 0.38)
    local cellW = math.floor((tableW - labelW) / 2)
    local textH = imgui.GetTextLineHeight()
    local rowH = math.max(24, math.floor(textH + 12))
    local dl = imgui.GetWindowDrawList()

    local bgA = imgui.ColorConvertFloat4ToU32(imgui.ImVec4(0.09, 0.11, 0.15, 0.55))
    local bgB = imgui.ColorConvertFloat4ToU32(imgui.ImVec4(0.13, 0.16, 0.21, 0.55))
    local bgH = imgui.ColorConvertFloat4ToU32(imgui.ImVec4(0.20, 0.24, 0.32, 0.75))
    local bgT = imgui.ColorConvertFloat4ToU32(imgui.ImVec4(0.16, 0.21, 0.29, 0.80))
    local lineC = imgui.ColorConvertFloat4ToU32(imgui.ImVec4(0.40, 0.46, 0.56, 0.35))

    local rowIndex = 0
    local function statRow(label, sText, aText, sCol, aCol, kind)
        local p = imgui.GetCursorScreenPos()
        local x0, y0 = p.x, p.y
        local x1 = x0 + tableW
        local y1 = y0 + rowH
        local bg
        if kind == 'head' then
            bg = bgH
        elseif kind == 'total' then
            bg = bgT
        else
            bg = (rowIndex % 2 == 0) and bgA or bgB
        end
        dl:AddRectFilled(imgui.ImVec2(x0, y0), imgui.ImVec2(x1, y1), bg, 6)
        dl:AddLine(imgui.ImVec2(x0 + labelW, y0 + 4), imgui.ImVec2(x0 + labelW, y1 - 4), lineC)
        dl:AddLine(imgui.ImVec2(x0 + labelW + cellW, y0 + 4), imgui.ImVec2(x0 + labelW + cellW, y1 - 4), lineC)
        local ty = y0 + math.floor((rowH - textH) * 0.5)
        local lc = (kind == 'head') and headCol or labelCol
        imgui.SetCursorScreenPos(imgui.ImVec2(x0 + padX, ty))
        imgui.TextColored(lc, '%s', u8(label))
        imgui.SetCursorScreenPos(imgui.ImVec2(x0 + labelW + padX, ty))
        imgui.TextColored(sCol or lc, '%s', u8(sText))
        imgui.SetCursorScreenPos(imgui.ImVec2(x0 + labelW + cellW + padX, ty))
        imgui.TextColored(aCol or lc, '%s', u8(aText))
        imgui.SetCursorScreenPos(imgui.ImVec2(x0, y1 + 3))
        rowIndex = rowIndex + 1
    end

    imgui.TextColored(C.accent, '%s', u8('Статистика'))
    imgui.SameLine(0, 14)
    imgui.TextColored(labelCol, '%s', u8('сессия и всё время'))
    imgui.Spacing()

    statRow('Показатель', 'Сессия', 'За всё время', headCol, headCol, 'head')
    statRow('Заработано', '+' .. sumFormat(monIn) .. ' $', '+' .. sumFormat(allMon) .. ' $', colIn, colIn)
    statRow('Потрачено', '-' .. sumFormat(monOut) .. ' $', '-' .. sumFormat(allSpend) .. ' $', colOut, colOut)
    statRow('Итог', sumFormat(netS) .. ' $', sumFormat(netA) .. ' $',
        netS >= 0 and colNetPos or colNetNeg, netA >= 0 and colNetPos or colNetNeg, 'total')
    statRow('AZ получено', '+' .. tostring(azIn) .. ' AZ', '+' .. tostring(allAzIn) .. ' AZ', colAzIn, colAzIn)
    statRow('AZ потрачено', '-' .. tostring(azOut) .. ' AZ', '-' .. tostring(allAzOut) .. ' AZ', colAzOut, colAzOut)
    statRow('Итог AZ', tostring(netAzS) .. ' AZ', tostring(netAzA) .. ' AZ',
        netAzS >= 0 and colAzIn or colAzOut, netAzA >= 0 and colAzIn or colAzOut, 'total')
    statRow('Печать Нефтяника', tostring(stamps), tostring(stampsAll), C.gold, C.gold)
    statRow('Кейсы', '-', tostring(casesN), neutral, C.gold)

    imgui.Spacing()
    local barW = math.max(240, imgui.GetContentRegionAvail().x - 12)
    drawStatBar('Деньги за сессию', {
        { v = monIn,  col = colIn,  label = 'Заработано' },
        { v = monOut, col = colOut, label = 'Потрачено' },
    }, barW, 14)
    drawStatBar('AZ за сессию', {
        { v = azIn,  col = colAzIn,  label = 'Получено' },
        { v = azOut, col = colAzOut, label = 'Потрачено' },
    }, barW, 14)

    imgui.Spacing()
    if tiButton('refresh', u8('Сбросить статистику'), imgui.ImVec2(190, 28), 'reset_sess') then
        intStats.zarmon, intStats.zaraz = 0, 0
        intStats.azSpent, intStats.azGained = 0, 0
        intStats.moneySpent, intStats.waterMoneySpent, intStats.groundMoneySpent = 0, 0, 0
        intStats.waterZarmon, intStats.groundZarmon = 0, 0
        intStats.stampSession = 0
        msg(u8('Статистика сброшена'))
    end
end
function drawSettings()
    card('##set_size', 76, function()
        cardTitle('Размер меню')

        local w = (imgui.GetContentRegionAvail().x - 16) / 3
        local scale = math.floor(tonumber(ini.set.uiScale) or 2)
        if scale < 1 or scale > 3 then scale = 2 end
        uiScaleUI[0] = scale

        local labels = { u8'Маленький', u8'Средний', u8'Большой' }
        for i = 1, 3 do
            if i > 1 then imgui.SameLine() end
            local active = (scale == i)
            if active then
                imgui.PushStyleColor(imgui.Col.Button, C.accent)
                imgui.PushStyleColor(imgui.Col.ButtonHovered, C.accent)
                imgui.PushStyleColor(imgui.Col.ButtonActive, C.accent)
            end
            if imgui.Button(labels[i] .. '##uisize' .. tostring(i), imgui.ImVec2(w, 28)) then
                uiScaleUI[0] = i
                ini.set.uiScale = i
                cachedMetrics = nil
                saveIni()
            end
            if active then
                imgui.PopStyleColor(3)
            end
        end
    end)

    card('##set_sound', 76, function()
        cardTitle('Звуки меню')
        if imgui.Checkbox(u8'Звук кликов', UIFX.soundBool) then
            ini.set.uiSounds = UIFX.soundBool[0]
            saveIni()
            UIFX.play('click')
        end
        imgui.SameLine()
        imgui.PushItemWidth(imgui.GetContentRegionAvail().x)
        if imgui.SliderInt('##uivol', UIFX.volInt, 0, 100) then ini.set.uiSoundVol = UIFX.volInt[0] end
        local okd, done = pcall(imgui.IsItemDeactivatedAfterEdit)
        if okd and done then saveIni(); UIFX.play('click') end
        imgui.PopItemWidth()
    end)

    card('##set_theme', 76, function()
        cardTitle('Тема')

        local w = (imgui.GetContentRegionAvail().x - 8) / 2
        local newYear = isNewYearTheme()

        if not newYear then
            imgui.PushStyleColor(imgui.Col.Button, C.accent)
        end

        if imgui.Button(u8'Обычная', imgui.ImVec2(w, 28)) then
            themeUI[0] = 0
            ini.set.uiTheme = 0
            applyThemeColors()
            saveIni()
        end

        if not newYear then
            imgui.PopStyleColor()
        end

        imgui.SameLine()

        if newYear then
            imgui.PushStyleColor(imgui.Col.Button, C.accent)
        end

        if imgui.Button(u8'Новый год', imgui.ImVec2(w, 28)) then
            themeUI[0] = 1
            ini.set.uiTheme = 1
            applyThemeColors()
            saveIni()
            pcall(SNOW.init)
        end

        if newYear then
            imgui.PopStyleColor()
        end
    end)

    card('##set_opts', 320, function()
        cardTitle('Опции')

        if imgui.Checkbox(u8'Запуск/остановка по клавише', bool.hotkeyEnabled) then
            ini.set.hotkeyEnabled = bool.hotkeyEnabled[0]
            saveIni()
        end
        imgui.SameLine()
        if imgui.Button(u8(hotkeyCapture and 'Нажмите кнопку...' or ('Бинд: ' .. hotkeyName(ini.set.hotkeyCode))), imgui.ImVec2(180, 28)) then
            hotkeyCapture = true
        end
        if hotkeyCapture then
            imgui.TextDisabled('%s', u8'Клавиатура или мышь; Esc — отмена')
        end
        imgui.Separator()

        if imgui.Checkbox(u8'HUD на экране', bool.showHUD) then
            ini.set.showHUD = bool.showHUD[0]
            saveIni()
        end

        if tiButton(
            'player-stop',
            u8'Остановить автопилот',
            imgui.ImVec2(205, 28),
            'ap_stop'
        ) then
            pcall(AP_Stop)
        end

    end)

    card('##set_barrels', 105, function()
        cardTitle('Бочки')

        local maxBarrels = math.max(1, CYCLE.maxBarrels or 23)
        local current = clamp(CYCLE.barrelCount or 0, 0, maxBarrels)

        imgui.ProgressBar(
            current / maxBarrels,
            imgui.ImVec2(-1, 20),
            string.format('%d / %d', current, maxBarrels)
        )

        local ok, state = pcall(stateToHuman, CYCLE.state)
        imgui.TextDisabled('%s', u8('Этап: ' .. tostring(ok and state or CYCLE.state)))

        imgui.SameLine()

        if tiButton(
            'refresh',
            u8'Сбросить счётчик',
            imgui.ImVec2(170, 26),
            'reset_cnt'
        ) then
            CYCLE.setBarrelCount(0)
        end
    end)

    card('##set_glass', 76, function()
        cardTitle('Стекло')
        local w = (imgui.GetContentRegionAvail().x - 8) / 2
        if tiButton('settings', u8'Настройки блюра', imgui.ImVec2(w, 28), 'glass_open') then
            NEXA_GLASS.settingsVisible[0] = true
        end
        imgui.SameLine()
        if tiButton('copy', u8'Копировать конфиг', imgui.ImVec2(w, 28), 'glass_copy') then
            pcall(nexaGlassCopyConfig)
        end
    end)
end

local CASE_PAGE = 1
local CASES_PER_PAGE = 12

function drawCases()

    local chests = {}

    for _, data in pairs(OilHelperJSON) do
        if type(data) == 'table' and data.type == 'Case' then
            local id = tonumber(data.larecID)
            if id and allCases[id] then
                chests[#chests + 1] = data
            end
        end
    end

    table.sort(chests, function(a, b)
        return (tonumber(a.larecID) or 0) < (tonumber(b.larecID) or 0)
    end)

    local total = #chests
    local pages = math.max(1, math.ceil(total / CASES_PER_PAGE))
    CASE_PAGE = clamp(CASE_PAGE, 1, pages)

    if tiButton('download', u8'Скачать PNG', imgui.ImVec2(135, 30), 'dl_png') then
        pcall(chestBuildQueue, true)
    end

    imgui.SameLine()
    if imgui.Button(u8'Обнулить##cases', imgui.ImVec2(100, 30)) then
        pcall(caseSet, 1)
    end

    imgui.SameLine()
    imgui.TextDisabled('%s', u8(string.format('Всего: %d', tonumber(caseSet(3)) or 0)))

    imgui.SameLine()
    imgui.SetCursorPosX(imgui.GetWindowWidth() - 170)

    if imgui.Button('<##case_prev', imgui.ImVec2(34, 30)) then
        CASE_PAGE = math.max(1, CASE_PAGE - 1)
    end

    imgui.SameLine()
    imgui.TextUnformatted(string.format('%d / %d', CASE_PAGE, pages))
    imgui.SameLine()

    if imgui.Button('>##case_next', imgui.ImVec2(34, 30)) then
        CASE_PAGE = math.min(pages, CASE_PAGE + 1)
    end

    if CHEST_DL.active or #(CHEST_DL.queue or {}) > 0 then
        imgui.TextDisabled('%s', u8(string.format(
            'Загрузка PNG: %d / %d',
            CHEST_DL.completed or 0,
            CHEST_DL.total or 0
        )))
    end

    imgui.Spacing()

    local colFlags = imgui.WindowFlags.NoScrollbar

    local availW = imgui.GetContentRegionAvail().x
    local sidePad = 16
    local colGap = 8
    local colW = (availW - sidePad * 2 - colGap) / 2
    local rowsPerCol = math.ceil(CASES_PER_PAGE / 2)
    local firstOnPage = (CASE_PAGE - 1) * CASES_PER_PAGE + 1

    local glass = NEXA_GLASS and NEXA_GLASS.isActive and NEXA_GLASS.isActive() and NEXA_GLASS or nil
    for col = 1, 2 do
        if col == 1 then
            imgui.SetCursorPosX(imgui.GetCursorPosX() + sidePad)
        else
            imgui.SameLine(0, colGap)
        end

        if glass then
            local t = glass.tint
            imgui.PushStyleColor(imgui.Col.ChildBg, imgui.ImVec4(t[0] * 0.3, t[1] * 0.3, t[2] * 0.3, glass.cardAlpha[0]))
            imgui.PushStyleColor(imgui.Col.Border, imgui.ImVec4(0.55, 0.62, 0.72, 0.45))
        end
        imgui.PushStyleVarVec2(imgui.StyleVar.WindowPadding, imgui.ImVec2(0, 0))
        imgui.BeginChild(
            '##case_column_' .. tostring(col),
            imgui.ImVec2(colW, 0),
            glass and true or false,
            colFlags
        )
        imgui.PopStyleVar()
        if glass then imgui.PopStyleColor(2) end

        for row = 1, rowsPerCol do
            local localIndex = (col - 1) * rowsPerCol + row
            local chest = chests[firstOnPage + localIndex - 1]

            if chest then
                local id = tonumber(chest.larecID)
                local name = tostring(allCases[id] or chest.larecName or id)
                local amount = tonumber(chest.larecKolvo) or 0
                local tex = getChestTexture(id)

                if tex then
                    pcall(function()
                        imgui.Image(tex, imgui.ImVec2(24, 24))
                    end)
                    imgui.SameLine(0, 7)
                end

                imgui.SetCursorPosY(imgui.GetCursorPosY() + 3)

                if amount > 0 then
                    imgui.TextColored(C.accent, '%s', u8(name))
                else
                    imgui.TextDisabled('%s', u8(name))
                end

                imgui.SameLine()
                imgui.SetCursorPosX(colW - 42)
                imgui.TextUnformatted('x' .. tostring(amount))

                imgui.SetCursorPosY(imgui.GetCursorPosY() + 5)
            end
        end

        imgui.EndChild()
    end
end

function drawDayStatsCard()
    local k = dayKey(DAY_VIEW_OFFSET)
    local v = DAY_STATS[k] or {mon=0, spent=0, azIn=0, azOut=0, stamps=0}
    cardTitle('Статистика по дням')
    imgui.PushStyleVarVec2(imgui.StyleVar.ItemSpacing, imgui.ImVec2(8, 4))
    if imgui.Button(u8('< Раньше') .. '##dayprev') then DAY_VIEW_OFFSET = DAY_VIEW_OFFSET - 1 end
    imgui.SameLine()
    if imgui.Button(u8('Сегодня') .. '##daytoday') then DAY_VIEW_OFFSET = 0 end
    imgui.SameLine()
    if imgui.Button(u8('Позже >') .. '##daynext') and DAY_VIEW_OFFSET < 0 then DAY_VIEW_OFFSET = DAY_VIEW_OFFSET + 1 end
    imgui.SameLine()
    imgui.TextColored(C.accent, '%s', u8(os.date('%d.%m.%Y', os.time() + DAY_VIEW_OFFSET * 86400)))
    imgui.PopStyleVar()
    kv('Заработано', '+' .. sumFormat(v.mon or 0) .. ' $', C.accent)
    kv('Потрачено', '-' .. sumFormat(v.spent or 0) .. ' $', C.accent)
    kv('AZ получено', '+' .. tostring(v.azIn or 0) .. ' AZ', C.accent)
    kv('AZ потрачено', '-' .. tostring(v.azOut or 0) .. ' AZ', C.accent)
    kv('Печать Нефтяника', tostring(v.stamps or 0), C.accent)
end

function drawInfo()
    local glass = NEXA_GLASS and NEXA_GLASS.isActive and NEXA_GLASS.isActive() and NEXA_GLASS or nil
    if glass then
        local t = glass.tint
        imgui.PushStyleColor(imgui.Col.ChildBg, imgui.ImVec4(t[0] * 0.3, t[1] * 0.3, t[2] * 0.3, glass.cardAlpha[0]))
        imgui.PushStyleColor(imgui.Col.Border, imgui.ImVec4(0.55, 0.62, 0.72, 0.45))
        imgui.PushStyleVarVec2(imgui.StyleVar.WindowPadding, imgui.ImVec2(14, 12))
    end
    imgui.PushStyleVarVec2(imgui.StyleVar.ItemSpacing, imgui.ImVec2(10, 4))
    if glass then
        imgui.BeginChild('##info_panel', imgui.ImVec2(0, 0), true, 0)
    end
    local okL, errL = pcall(function()
        drawDayStatsCard()
        cardTitle('Лучший рабочий сет для водных нефтевышек')
        kv('Оптовая декларация (фулл)', '+35% к зарплате, +5 AZ-Coins за бочку', C.accent)
        kv('Скин «Воинственная нежить»', '+30% к оплате за доставку бочек', C.accent)
        kv('Охранник', 'до +26% к зарплате на водных вышках', C.accent)
        kv('Подселение в Mason Tower', '+18% к зарплате, +1 AZ-Coin за бочку', C.accent)
        kv('Дирижабль «Черная жемчужина» (Tier 3)', '23 бочки, +13% к зарплате', C.accent)
        kv('Аксессуар (Аппа или TV-Робот)', '+4% к зарплате', C.accent)
        kv('Сертификат', 'Безлимитная доставка бочек', C.accent)
    end)
    if not okL then print('[NexaOilBot] info left: ' .. tostring(errL)) end

    imgui.Spacing()
    imgui.Separator()
    imgui.Spacing()

    local okR, errR = pcall(function()
        cardTitle('Как пользоваться')
        local hk = 'Выкл'
        if ini.set.hotkeyEnabled then
            local okH, name = pcall(hotkeyName, ini.set.hotkeyCode)
            if okH and name then hk = name end
        end
        kv('Старт / стоп цикла', hk)
        kv('Открыть меню', '/oilh')
        kv('Лицензия', '/oillic')
        kv('Перенос HUD', 'двойной ЛКМ по панели')
        kv('Размер меню', 'иконки размера меню в верхней панели')
    end)
    if not okR then print('[NexaOilBot] info right: ' .. tostring(errR)) end
    if glass then imgui.EndChild() end
    imgui.PopStyleVar(glass and 2 or 1)
    if glass then imgui.PopStyleColor(2) end
end

imgui.OnFrame(function()
    return bool.LicenseWinState and bool.LicenseWinState[0]
end, function()
    local nCol, nVar = 0, 0
    local okP, a, b = pcall(pushTheme)
    if okP then nCol, nVar = a or 0, b or 0 end
    local began = false
    local ok, err = pcall(function()
        local sizeX, sizeY = getScreenResolution()
        local w = math.floor(math.min(960, sizeX * 0.92, sizeY * 0.92 * 16 / 9))
        local h = math.floor(w * 9 / 16)
        imgui.SetNextWindowPos(imgui.ImVec2(sizeX / 2, sizeY / 2), imgui.Cond.Always, imgui.ImVec2(0.5, 0.5))
        imgui.SetNextWindowSize(imgui.ImVec2(w, h), imgui.Cond.Always)
        local flags = imgui.WindowFlags.NoTitleBar
            + imgui.WindowFlags.NoResize
            + imgui.WindowFlags.NoMove
            + imgui.WindowFlags.NoCollapse
            + imgui.WindowFlags.NoScrollbar
            + imgui.WindowFlags.NoScrollWithMouse
        imgui.PushStyleColor(imgui.Col.WindowBg, imgui.ImVec4(0, 0, 0, 1))
        nCol = nCol + 1
        imgui.Begin(u8'NexaOilBot · Лицензия', bool.LicenseWinState, flags)
        began = true
        if not LICENSE.art and os.clock() >= (LICENSE.artRetry or 0) then
            LICENSE.artRetry = os.clock() + 2
            local path = getWorkingDirectory() .. '\\resource\\NexaOilBot\\img\\lic.png'
            local why = 'файл не найден'
            if doesFileExist(path) then
                local okTex, tex = pcall(imgui.CreateTextureFromFile, path)
                if okTex and tex ~= nil and tex ~= ffi.NULL then
                    LICENSE.art = tex
                else
                    why = 'текстура не создана: ' .. tostring(tex)
                end
            end
            if not LICENSE.art and why ~= LICENSE.artError then
                LICENSE.artError = why
                print('[NexaOilBot] lic.png: ' .. why .. ' (' .. path .. ')')
            end
        end

        local draw = imgui.GetWindowDrawList()
        local p = imgui.GetWindowPos()
        if LICENSE.art then
            draw:AddImage(LICENSE.art, p, imgui.ImVec2(p.x + w, p.y + h))
        end

        local function color(r, g, b, alpha)
            return imgui.GetColorU32Vec4(imgui.ImVec4(r, g, b, alpha or 1))
        end
        local cardX, cardY = math.floor(w * 0.045), math.floor(h * 0.08)
        local cardW, cardH = math.floor(w * 0.46), h - cardY * 2
        local c1 = imgui.ImVec2(p.x + cardX, p.y + cardY)
        local c2 = imgui.ImVec2(c1.x + cardW, c1.y + cardH)
        draw:AddRectFilled(c1, c2, color(0.07, 0.07, 0.09, 0.94), 16)
        draw:AddRect(c1, c2, color(1, 1, 1, 0.08), 16)

        local left, colW = cardX + 28, cardW - 56
        local function row(y)
            imgui.SetCursorPos(imgui.ImVec2(left, cardY + math.floor(cardH * y)))
        end

        imgui.PushStyleVarFloat(imgui.StyleVar.FrameRounding, 10)
        imgui.PushStyleVarVec2(imgui.StyleVar.FramePadding, imgui.ImVec2(14, 11))

        row(0.07); imgui.SetWindowFontScale(1.9)
        imgui.TextColored(C.accent, 'NexaOilBot')
        imgui.SetWindowFontScale(1.0)
        row(0.18); imgui.TextDisabled(u8'Активация лицензии')
        local lineY = p.y + cardY + math.floor(cardH * 0.25)
        draw:AddRectFilled(imgui.ImVec2(p.x + left, lineY), imgui.ImVec2(p.x + left + 46, lineY + 3), imgui.GetColorU32Vec4(C.accent), 2)
        local tone, title = C.accent, u8'Лицензия не активна'
        if LICENSE.checking then tone, title = C.gold, u8'Проверяем ключ...'
        elseif LICENSE.active then tone, title = C.green, u8'Лицензия активна' end
        local detail = LICENSE.message ~= '' and LICENSE.message or tostring(LICENSE.status or '-')
        if LICENSE.expires_at and tonumber(LICENSE.expires_at) then
            detail = 'Действует до ' .. tostring(os.date('%d.%m.%Y %H:%M', tonumber(LICENSE.expires_at)))
        end
        local boxY = p.y + cardY + math.floor(cardH * 0.31)
        local boxH = math.floor(cardH * 0.17)
        local b1 = imgui.ImVec2(p.x + left, boxY)
        draw:AddRectFilled(b1, imgui.ImVec2(b1.x + colW, boxY + boxH), color(1, 1, 1, 0.05), 10)
        draw:AddCircleFilled(imgui.ImVec2(b1.x + 20, boxY + boxH / 2), 6, imgui.GetColorU32Vec4(tone), 16)
        local lineH = imgui.GetTextLineHeight()
        imgui.SetCursorScreenPos(imgui.ImVec2(b1.x + 38, boxY + boxH / 2 - lineH - 1))
        imgui.TextColored(tone, '%s', title)
        imgui.SetCursorScreenPos(imgui.ImVec2(b1.x + 38, boxY + boxH / 2 + 2))
        imgui.TextDisabled('%s', u8(detail))

        row(0.53); imgui.TextDisabled(u8'Ключ доступа')
        row(0.59); imgui.PushItemWidth(colW)
        imgui.InputTextWithHint('##lic_key_plate', u8'Вставьте ключ', licenseKeyBuf, 96)
        imgui.PopItemWidth()

        row(0.73)
        imgui.PushStyleColor(imgui.Col.Button, C.accent)
        imgui.PushStyleColor(imgui.Col.ButtonHovered, C.accent)
        imgui.PushStyleColor(imgui.Col.ButtonActive, C.accent)
        if imgui.Button(LICENSE.checking and u8'Проверка...##lic_check' or u8'Активировать##lic_check', imgui.ImVec2(colW, 40)) and not LICENSE.checking then
            local key = ffi.string(licenseKeyBuf)
            ini.set.licenseKey = key
            saveIni()
            LICENSE_RunCheck(key, false, function(active)
                if active and bool.LicenseWinState then bool.LicenseWinState[0] = false end
            end)
        end
        imgui.PopStyleColor(3)

        row(0.86)
        local bw = math.floor((colW - 8) / 2)
        if imgui.Button(u8'Мой HWID', imgui.ImVec2(bw, 34)) then
            local okh, hwid = pcall(get_hwid)
            if okh and hwid then
                msgChat('{FFFFFF}HWID: {FFD700}' .. tostring(hwid))
                print('[NexaOilBot] HWID=' .. tostring(hwid))
            else
                msgChat('{FF634F}HWID: ' .. tostring(hwid))
            end
        end
        imgui.SameLine(0, 8)
        if imgui.Button(u8'Закрыть', imgui.ImVec2(bw, 34)) then
            bool.LicenseWinState[0] = false
        end
        imgui.PopStyleVar(2)

        imgui.End()
        began = false
    end)
    if not ok then
        print('[NexaOilBot] license ui: ' .. tostring(err))
        if began then pcall(imgui.End) end
    end
    if nCol > 0 then pcall(function() imgui.PopStyleColor(nCol) end) end
    if nVar > 0 then pcall(function() imgui.PopStyleVar(nVar) end) end
end)

function cycleToggleClick()
    if CYCLE.enabled then
        CYCLE.enabled = false
        pcall(CYCLE_Stop, 'Стоп')
        return
    end
    if not isCharInAnyCar(PLAYER_PED) then
        msgChat('{FF634F}Сядь в дирижабль (модель 9200)')
        return
    end
    local car = storeCarCharIsInNoSave(PLAYER_PED)
    local ok, model = pcall(getCarModel, car)
    if not (ok and model == 9200) then
        msgChat('{FF634F}Нужен дирижабль модели 9200')
        return
    end
    OWN.car = car
    pcall(prepareDrive)
    CYCLE.water = true
    GPS.sub = 2
    CYCLE.maxBarrels = 23
    CYCLE.beginSession()
    pcall(CYCLE_NextRig)
end

function drawTopControlBar()
    local running = (CYCLE.enabled == true)
    local mode = 'LEGIT'
    local maxShow = math.max(1, CYCLE.maxBarrels or 23)
    local curShow = math.max(0, math.min(maxShow, CYCLE.barrelCount or 0))
    local status = string.format('%s · %s · %d/%d',
        running and 'ON' or 'OFF', mode, curShow, maxShow)

    local dl = imgui.GetWindowDrawList()
    local pad = 5
    local p0 = imgui.GetCursorScreenPos()
    p0.x = p0.x + pad

    local availW = imgui.GetContentRegionAvail().x - (pad * 2)
    local barH = 40
    local r = barH * 0.5
    local p1 = imgui.ImVec2(p0.x + availW, p0.y + barH)

    local bg = imgui.ColorConvertFloat4ToU32(imgui.ImVec4(0.12, 0.13, 0.16, 0.97))
    local border = imgui.ColorConvertFloat4ToU32(imgui.ImVec4(0.30, 0.32, 0.36, 1.0))
    pcall(function()
        dl:AddRectFilled(p0, p1, bg, r)
        dl:AddRect(p0, p1, border, r, 15, 1.15)
    end)

    imgui.Dummy(imgui.ImVec2(availW, barH))
    local saved = imgui.GetCursorScreenPos()

    local btnH = 26
    local padY = (barH - btnH) * 0.5
    local padX = 14
    imgui.SetCursorScreenPos(imgui.ImVec2(p0.x + padX, p0.y + padY))

    local pillCol = running and C.green or C.dim
    imgui.AlignTextToFramePadding()
    imgui.TextColored(pillCol, '%s', u8(status))
    imgui.SameLine(0, 10)

    if running then
        imgui.PushStyleColor(imgui.Col.Button, imgui.ImVec4(0.88, 0.24, 0.22, 0.95))
        imgui.PushStyleColor(imgui.Col.ButtonHovered, imgui.ImVec4(1.0, 0.32, 0.28, 1.0))
        imgui.PushStyleColor(imgui.Col.ButtonActive, imgui.ImVec4(0.72, 0.16, 0.14, 1.0))
    else
        imgui.PushStyleColor(imgui.Col.Button, imgui.ImVec4(0.26, 0.62, 0.30, 0.95))
        imgui.PushStyleColor(imgui.Col.ButtonHovered, imgui.ImVec4(0.34, 0.72, 0.36, 1.0))
        imgui.PushStyleColor(imgui.Col.ButtonActive, imgui.ImVec4(0.20, 0.50, 0.22, 1.0))
    end
    if imgui.Button(running and u8('Стоп##top_cycle') or u8('Старт##top_cycle'), imgui.ImVec2(78, btnH)) then
        cycleToggleClick()
    end
    imgui.PopStyleColor(3)

    imgui.SameLine(0, 12)
    imgui.AlignTextToFramePadding()
    imgui.TextDisabled('%s', u8('Размер'))
    imgui.SameLine(0, 5)

    local scale = math.floor(tonumber(ini.set.uiScale) or 2)
    if scale < 1 or scale > 3 then scale = 2 end
    local sizeIcons = { 'device-mobile', 'device-tablet', 'device-desktop' }
    local sizeFallback = { 'S', 'M', 'L' }
    imgui.PushStyleVarVec2(imgui.StyleVar.FramePadding, imgui.ImVec2(5, 5))
    for i = 1, 3 do
        if i > 1 then imgui.SameLine(0, 3) end
        local active = (scale == i)
        if active then
            imgui.PushStyleColor(imgui.Col.Button, C.accent)
            imgui.PushStyleColor(imgui.Col.ButtonHovered, C.accent)
            imgui.PushStyleColor(imgui.Col.ButtonActive, C.accent)
        end
        local glyph = TI.glyph(sizeIcons[i])
        local caption = (glyph ~= '' and glyph or sizeFallback[i]) .. '##top_size' .. tostring(i)
        if imgui.Button(caption, imgui.ImVec2(24, btnH)) then
            ini.set.uiScale = i
            if uiScaleUI then uiScaleUI[0] = i end
            cachedMetrics = nil
            saveIni()
        end
        if active then imgui.PopStyleColor(3) end
    end
    imgui.PopStyleVar()

    imgui.SameLine(0, 10)
    imgui.AlignTextToFramePadding()
    local okState, human = pcall(stateToHuman, CYCLE.state)
    local stage = tostring(okState and human or (CYCLE.state or '-'))
    imgui.TextDisabled('%s', u8(stage))
    local closeW = 26
    local closeX = p0.x + availW - padX - closeW
    imgui.SetCursorScreenPos(imgui.ImVec2(closeX, p0.y + padY))
    imgui.PushStyleColor(imgui.Col.Button, imgui.ImVec4(0.18, 0.18, 0.20, 0.0))
    imgui.PushStyleColor(imgui.Col.ButtonHovered, imgui.ImVec4(0.90, 0.28, 0.26, 0.85))
    imgui.PushStyleColor(imgui.Col.ButtonActive, imgui.ImVec4(0.75, 0.18, 0.16, 1.0))
    if imgui.Button('X##close_pill', imgui.ImVec2(closeW, btnH)) then
        bool.WinState[0] = false
        hotkeyCapture = false
    end
    imgui.PopStyleColor(3)

    imgui.SetCursorScreenPos(saved)
end

imgui.OnFrame(function() return bool.WinState[0] end, function()
    pcall(SNOW.draw)
    local nCol, nVar = 0, 0
    local okP, a, b = pcall(pushTheme, true)
    if okP then nCol, nVar = a or 0, b or 0 end
    local began, sideOpen, contentOpen = false, false, false
    local ok, err = pcall(function()
        local metrics = uiMetrics()
        local sizeX, sizeY = metrics.sx, metrics.sy
        local menuW, menuH = metrics.menuW, metrics.menuH

        imgui.SetNextWindowPos(
            imgui.ImVec2(sizeX / 2, sizeY / 2),
            imgui.Cond.FirstUseEver,
            imgui.ImVec2(0.5, 0.5)
        )

        imgui.SetNextWindowSize(
            imgui.ImVec2(menuW, menuH),
            imgui.Cond.Always
        )

        local flags = imgui.WindowFlags.NoTitleBar
            + imgui.WindowFlags.NoCollapse
            + imgui.WindowFlags.NoResize
        imgui.Begin('##NexaOilBot', bool.WinState, flags)
        began = true

        local mainPos  = imgui.GetWindowPos()
        local mainSize = imgui.GetWindowSize()
        local mainPadX, mainPadY = 18, 16
        local mainSideW = 188
        if NEXA_GLASS and NEXA_GLASS.enabled and NEXA_GLASS.enabled[0] then
            local dl = imgui.GetWindowDrawList()
            local x1 = mainPos.x + mainPadX
            local x2 = mainPos.x + mainPadX + mainSideW
            local y1 = mainPos.y + mainPadY
            local y2 = mainPos.y + mainSize.y - mainPadY
            local col = imgui.ColorConvertFloat4ToU32(imgui.ImVec4(0.09, 0.09, 0.10, 1.00))
            dl:AddRectFilled(imgui.ImVec2(x1, y1), imgui.ImVec2(x2, y2), col, 8, imgui.DrawCornerFlags.All)
            local gx1 = mainPos.x + mainPadX + mainSideW + 10
            local gx2 = mainPos.x + mainSize.x - mainPadX
            local gy1 = mainPos.y + mainPadY
            local gy2 = mainPos.y + mainSize.y - mainPadY
            local edge = imgui.ColorConvertFloat4ToU32(imgui.ImVec4(0.55, 0.62, 0.72, 0.32))
            dl:AddRect(imgui.ImVec2(gx1, gy1), imgui.ImVec2(gx2, gy2), edge, 11, imgui.DrawCornerFlags.All, 1)
        end
        local logo = getOilbotLogo()
        local topH = 40
        local sideW = 188
        local winW = imgui.GetWindowWidth()
        local padR = 14
        local wider = 14
        local pillX = sideW - wider + 40
        local pillW = math.max(220, winW - pillX - padR)
        local rowY = imgui.GetCursorPosY()
        local logoAspect = 2119 / 742
        local logoH = topH
        local logoW = math.floor(logoH * logoAspect + 0.5)
        if logoW > sideW - 4 then
            logoW = sideW - 4
            logoH = math.max(1, math.floor(logoW / logoAspect + 0.5))
        end
        if logo then
            local logoX = math.floor((sideW - logoW) * 0.5)
            local logoY = rowY + math.floor((topH - logoH) * 0.5)
            imgui.SetCursorPos(imgui.ImVec2(logoX - 10, logoY))
            imgui.Image(logo, imgui.ImVec2(logoW + 60, logoH + 20))
        else
            local name = 'NexaOilBot'
            local ver = u8('v' .. tostring(thisScript().version))
            local nameW = imgui.CalcTextSize(name).x
            imgui.SetCursorPos(imgui.ImVec2(math.max(0, (sideW - nameW) * 0.5), rowY + 4))
            imgui.TextColored(C.accent, '%s', name)
            local verW = imgui.CalcTextSize(ver).x
            imgui.SetCursorPos(imgui.ImVec2(math.max(0, (sideW - verW) * 0.5), rowY + 20))
            imgui.TextDisabled('%s', ver)
        end
        imgui.SetCursorPos(imgui.ImVec2(0, rowY))
        imgui.SetCursorPos(imgui.ImVec2(pillX, rowY))
        imgui.PushStyleColor(imgui.Col.ChildBg, imgui.ImVec4(0, 0, 0, 0))
        imgui.PushStyleColor(imgui.Col.Border, imgui.ImVec4(0, 0, 0, 0))
        imgui.BeginChild('##top_pill_row', imgui.ImVec2(pillW, topH + 4), false,
            imgui.WindowFlags.NoScrollbar + imgui.WindowFlags.NoScrollWithMouse)
        imgui.SetCursorPosY(4)
        pcall(drawTopControlBar)
        imgui.EndChild()
        imgui.PopStyleColor(2)

        imgui.Spacing()

        local sideFlags = imgui.WindowFlags.NoScrollbar + imgui.WindowFlags.NoScrollWithMouse
        local contentFlags = 0
        imgui.BeginChild('##side', imgui.ImVec2(188, 0), true, sideFlags)
        sideOpen = true
        pcall(function()
            local w = imgui.GetContentRegionAvail().x
            pcall(drawSidebarTabs, w)
            local h = imgui.GetWindowHeight()
            local footH = 64
            imgui.SetCursorPosY(math.max(imgui.GetCursorPosY() + 4, h - footH))
            imgui.Separator()
            pcall(drawSidebarProfile, w)
        end)
        imgui.EndChild(); sideOpen = false
        imgui.SameLine()

        local nexaGlassOn = NEXA_GLASS and NEXA_GLASS.enabled and NEXA_GLASS.enabled[0]
        if nexaGlassOn then
            imgui.PushStyleColor(imgui.Col.ChildBg, imgui.ImVec4(0, 0, 0, 0))
        end
        imgui.BeginChild('##right_col', imgui.ImVec2(0, 0), false, contentFlags)
        if nexaGlassOn then
            imgui.PopStyleColor()
            local cpos = imgui.GetWindowPos()
            local csz  = imgui.GetWindowSize()
            local rect = {
                x1 = cpos.x,
                y1 = mainPos.y + mainPadY,
                x2 = cpos.x + csz.x,
                y2 = cpos.y + csz.y,
            }
            NEXA_GLASS.panel = rect
            NEXA_GLASS.blurRect = rect
        end
        contentOpen = true
        local fadeOn = pcall(imgui.PushStyleVarFloat, imgui.StyleVar.Alpha, UIFX.tabAlpha())
        pcall(function()
            local hideBar = (curTab == 1 or curTab == 4)
            if hideBar then
                pcall(function() imgui.PushStyleVarFloat(imgui.StyleVar.ScrollbarSize, 0.0) end)
            end
            if curTab == 1 then drawRigs()
            elseif curTab == 2 then drawStats()
            elseif curTab == 3 then drawSettings()
            elseif curTab == 4 then drawCases()
            else drawInfo() end
            if hideBar then
                pcall(function() imgui.PopStyleVar(1) end)
            end
        end)
        if fadeOn then imgui.PopStyleVar(1) end
        imgui.EndChild(); contentOpen = false
        UIFX.genericClick()
        imgui.End(); began = false
    end)
    if not ok then
        print('[NexaOilBot] ui: ' .. tostring(err))
        if contentOpen then pcall(imgui.EndChild) end
        if sideOpen then pcall(imgui.EndChild) end
        if began then pcall(imgui.End) end
    end
    if nCol > 0 then pcall(function() imgui.PopStyleColor(nCol) end) end
    if nVar > 0 then pcall(function() imgui.PopStyleVar(nVar) end) end
end)

NEXA_GLASS = {
    settingsVisible = imgui.new.bool(false),
    enabled    = imgui.new.bool(ini.set.glassEnabled),
    alpha      = imgui.new.float(ini.set.glassAlpha),
    depth      = imgui.new.float(ini.set.glassDepth),
    blurPixels = imgui.new.float(ini.set.glassBlurPixels),
    iterations = imgui.new.float(ini.set.glassIterations),
    radius     = imgui.new.float(ini.set.glassRadius),
    edgeAlpha  = imgui.new.float(ini.set.glassEdgeAlpha),
    fadeSteps  = imgui.new.float(ini.set.glassFadeSteps),
    cardAlpha  = imgui.new.float(ini.set.glassCardAlpha),
    tint       = imgui.new.float[4](ini.set.glassTintR, ini.set.glassTintG, ini.set.glassTintB, ini.set.glassTintA),
    panel      = nil,
}

function NEXA_GLASS.isActive()
    return NEXA_GLASS.enabled ~= nil and NEXA_GLASS.enabled[0] == true
end

function NEXA_GLASS.syncIni()
    local s = ini.set
    s.glassEnabled    = NEXA_GLASS.enabled[0] == true
    s.glassAlpha      = tonumber(NEXA_GLASS.alpha[0]) or 0.88
    s.glassDepth      = tonumber(NEXA_GLASS.depth[0]) or 14
    s.glassBlurPixels = tonumber(NEXA_GLASS.blurPixels[0]) or 4
    s.glassIterations = tonumber(NEXA_GLASS.iterations[0]) or 2
    s.glassRadius     = tonumber(NEXA_GLASS.radius[0]) or 11
    s.glassEdgeAlpha  = tonumber(NEXA_GLASS.edgeAlpha[0]) or 0.16
    s.glassFadeSteps  = tonumber(NEXA_GLASS.fadeSteps[0]) or 6
    s.glassCardAlpha  = tonumber(NEXA_GLASS.cardAlpha[0]) or 0.62
    s.glassTintR      = tonumber(NEXA_GLASS.tint[0]) or 0.58
    s.glassTintG      = tonumber(NEXA_GLASS.tint[1]) or 0.66
    s.glassTintB      = tonumber(NEXA_GLASS.tint[2]) or 0.86
    s.glassTintA      = tonumber(NEXA_GLASS.tint[3]) or 0.28
end

NEXA_BLUR = NEXA_BLUR or {
    downsample   = 4,
    iterations   = 2,
    enabled      = true,
    unsupported  = false,
    initialized  = false,
    width        = 0,
    height       = 0,
    blurWidth    = 0,
    blurHeight   = 0,
    device       = nil,
    textureA     = nil,
    textureB     = nil,
    surfaceA     = nil,
    surfaceB     = nil,
    shader       = nil,
    stateBlock   = nil,
    compiler     = nil,
    compilerKind = nil,
    lastError    = nil,
    retryAt      = 0,
    busy         = false,
}

function nexaBlurCdef()
    if NEXA_BLUR.cdefReady then return true end
    pcall(ffi.cdef, [[
        typedef struct NexaBlurRect {
            long left;
            long top;
            long right;
            long bottom;
        } NexaBlurRect;

        typedef struct NexaBlurViewport {
            unsigned long X;
            unsigned long Y;
            unsigned long Width;
            unsigned long Height;
            float MinZ;
            float MaxZ;
        } NexaBlurViewport;

        typedef struct NexaBlurVertex {
            float x;
            float y;
            float z;
            float rhw;
            unsigned int color;
            float u;
            float v;
        } NexaBlurVertex;
    ]])
    pcall(ffi.cdef, [[
        long __stdcall D3DXCompileShader(
            const char* pSrcData,
            unsigned int SrcDataLen,
            const void* pDefines,
            void* pInclude,
            const char* pFunctionName,
            const char* pProfile,
            unsigned long Flags,
            void** ppShader,
            void** ppErrorMsgs,
            void** ppConstantTable
        );
    ]])
    pcall(ffi.cdef, [[
        long __stdcall D3DCompile(
            const void* pSrcData,
            size_t SrcDataSize,
            const char* pSourceName,
            const void* pDefines,
            void* pInclude,
            const char* pEntrypoint,
            const char* pTarget,
            unsigned int Flags1,
            unsigned int Flags2,
            void** ppCode,
            void** ppErrorMsgs
        );
    ]])
    NEXA_BLUR.cdefReady = true
    return true
end

nexaBlurMethodTypes      = nexaBlurMethodTypes or {}
nexaBlurVoidTriplePtrType = nexaBlurVoidTriplePtrType or ffi.typeof('void***')
nexaBlurConstDwordPtrType = nexaBlurConstDwordPtrType or ffi.typeof('const unsigned long*')

function nexaBlurMethod(object, index, signature)
    if object == nil then return nil end
    local methodType = nexaBlurMethodTypes[signature]
    if methodType == nil then
        local okType, parsedType = pcall(ffi.typeof, signature)
        if not okType or parsedType == nil then return nil end
        methodType = parsedType
        nexaBlurMethodTypes[signature] = methodType
    end
    local vtable = ffi.cast(nexaBlurVoidTriplePtrType, object)
    if vtable == nil or vtable[0] == nil or vtable[0][index] == nil then return nil end
    return ffi.cast(methodType, vtable[0][index])
end

function nexaBlurReleaseCom(object)
    if object == nil then return end
    local release = nexaBlurMethod(object, 2, 'unsigned long (__stdcall*)(void*)')
    if release then pcall(release, object) end
end

function nexaBlurRelease()
    nexaBlurReleaseCom(NEXA_BLUR.stateBlock)
    nexaBlurReleaseCom(NEXA_BLUR.shader)
    nexaBlurReleaseCom(NEXA_BLUR.surfaceA)
    nexaBlurReleaseCom(NEXA_BLUR.surfaceB)
    nexaBlurReleaseCom(NEXA_BLUR.textureA)
    nexaBlurReleaseCom(NEXA_BLUR.textureB)

    NEXA_BLUR.stateBlock  = nil
    NEXA_BLUR.shader      = nil
    NEXA_BLUR.surfaceA    = nil
    NEXA_BLUR.surfaceB    = nil
    NEXA_BLUR.textureA    = nil
    NEXA_BLUR.textureB    = nil
    NEXA_BLUR.device      = nil
    NEXA_BLUR.initialized = false
    NEXA_BLUR.width       = 0
    NEXA_BLUR.height      = 0
    NEXA_BLUR.blurWidth   = 0
    NEXA_BLUR.blurHeight  = 0
end

function nexaBlurLoadCompiler()
    if NEXA_BLUR.compiler then return true end
    nexaBlurCdef()

    for _, name in ipairs({
        'd3dx9_43', 'd3dx9_42', 'd3dx9_41', 'd3dx9_40',
        'd3dx9_39', 'd3dx9_38', 'd3dx9_37', 'd3dx9_36'
    }) do
        local ok, lib = pcall(ffi.load, name)
        if ok and lib then
            local hasSymbol = pcall(function() return lib.D3DXCompileShader end)
            if hasSymbol then
                NEXA_BLUR.compiler = lib
                NEXA_BLUR.compilerKind = 'd3dx'
                return true
            end
        end
    end

    for _, name in ipairs({'d3dcompiler_47', 'd3dcompiler_46', 'd3dcompiler_43'}) do
        local ok, lib = pcall(ffi.load, name)
        if ok and lib then
            local hasSymbol = pcall(function() return lib.D3DCompile end)
            if hasSymbol then
                NEXA_BLUR.compiler = lib
                NEXA_BLUR.compilerKind = 'd3dcompiler'
                return true
            end
        end
    end

    NEXA_BLUR.lastError = 'DirectX shader compiler was not found'
    NEXA_BLUR.unsupported = true
    return false
end

function nexaBlurBufferPointer(buffer)
    local getPointer = nexaBlurMethod(buffer, 3, 'void* (__stdcall*)(void*)')
    if not getPointer then return nil end
    local ok, pointer = pcall(getPointer, buffer)
    return ok and pointer or nil
end

function nexaBlurCompileShader(device)
    if NEXA_BLUR.shader then return true end
    if not nexaBlurLoadCompiler() then return false end

    local source = [[
        sampler2D sourceSampler : register(s0);
        float4 sampleOffset : register(c0);

        float4 main(float2 uv : TEXCOORD0) : COLOR0
        {
            float4 color = tex2D(sourceSampler, uv) * 0.2270270270;
            color += tex2D(sourceSampler, uv + sampleOffset.xy * 1.3846153846) * 0.3162162162;
            color += tex2D(sourceSampler, uv - sampleOffset.xy * 1.3846153846) * 0.3162162162;
            color += tex2D(sourceSampler, uv + sampleOffset.xy * 3.2307692308) * 0.0702702703;
            color += tex2D(sourceSampler, uv - sampleOffset.xy * 3.2307692308) * 0.0702702703;
            return color;
        }
    ]]

    local code   = ffi.new('void*[1]')
    local errors = ffi.new('void*[1]')
    local hr

    if NEXA_BLUR.compilerKind == 'd3dx' then
        local constants = ffi.new('void*[1]')
        local ok, result = pcall(
            NEXA_BLUR.compiler.D3DXCompileShader,
            source, #source, nil, nil, 'main', 'ps_2_0', 0,
            code, errors, constants
        )
        hr = ok and result or -1
        if constants[0] ~= nil then nexaBlurReleaseCom(constants[0]) end
    else
        local ok, result = pcall(
            NEXA_BLUR.compiler.D3DCompile,
            source, #source, 'NexaOilBotGlass', nil, nil,
            'main', 'ps_2_0', 0, 0, code, errors
        )
        hr = ok and result or -1
    end

    if errors[0] ~= nil then nexaBlurReleaseCom(errors[0]) end
    if tonumber(hr) < 0 or code[0] == nil then
        NEXA_BLUR.lastError = 'Pixel shader compilation failed'
        if code[0] ~= nil then nexaBlurReleaseCom(code[0]) end
        return false
    end

    local bytecode = nexaBlurBufferPointer(code[0])
    if bytecode == nil then
        nexaBlurReleaseCom(code[0])
        NEXA_BLUR.lastError = 'Compiled shader bytecode is unavailable'
        return false
    end

    local output = ffi.new('void*[1]')
    local createPixelShader = nexaBlurMethod(
        device, 106,
        'long (__stdcall*)(void*, const unsigned long*, void**)'
    )
    if not createPixelShader then
        nexaBlurReleaseCom(code[0])
        NEXA_BLUR.lastError = 'IDirect3DDevice9::CreatePixelShader is unavailable'
        return false
    end

    local ok, result = pcall(
        createPixelShader,
        device,
        ffi.cast(nexaBlurConstDwordPtrType, bytecode),
        output
    )
    nexaBlurReleaseCom(code[0])

    if not ok or tonumber(result) < 0 or output[0] == nil then
        NEXA_BLUR.lastError = 'CreatePixelShader failed'
        return false
    end

    NEXA_BLUR.shader = output[0]
    return true
end

function nexaBlurCreateTexture(device, width, height)
    local output = ffi.new('void*[1]')
    local createTexture = nexaBlurMethod(
        device, 23,
        'long (__stdcall*)(void*, unsigned int, unsigned int, unsigned int, unsigned long, int, int, void**, void*)'
    )
    if not createTexture then return nil, nil end

    local ok, hr = pcall(
        createTexture,
        device,
        width, height,
        1,
        0x00000001,
        21,
        0,
        output,
        nil
    )
    if not ok or tonumber(hr) < 0 or output[0] == nil then return nil, nil end

    local texture = output[0]
    local surfaceOutput = ffi.new('void*[1]')
    local getSurfaceLevel = nexaBlurMethod(
        texture, 18,
        'long (__stdcall*)(void*, unsigned int, void**)'
    )
    if not getSurfaceLevel then
        nexaBlurReleaseCom(texture)
        return nil, nil
    end

    ok, hr = pcall(getSurfaceLevel, texture, 0, surfaceOutput)
    if not ok or tonumber(hr) < 0 or surfaceOutput[0] == nil then
        nexaBlurReleaseCom(texture)
        return nil, nil
    end

    return texture, surfaceOutput[0]
end

function nexaBlurCreateResources()
    if not NEXA_BLUR.enabled or NEXA_BLUR.unsupported then return false end
    if os.clock() < (NEXA_BLUR.retryAt or 0) then return false end
    if not imgui.GetRenderer then return false end

    local okRenderer, renderer = pcall(imgui.GetRenderer)
    if not okRenderer or not renderer or renderer.d3ddevice == nil then return false end

    local device = renderer.d3ddevice
    local screenWidth, screenHeight = getScreenResolution()
    local divisor = math.max(2, tonumber(NEXA_BLUR.downsample) or 4)
    local blurWidth  = math.max(64, math.floor(screenWidth  / divisor))
    local blurHeight = math.max(64, math.floor(screenHeight / divisor))

    if NEXA_BLUR.initialized and
       NEXA_BLUR.device == device and
       NEXA_BLUR.width == screenWidth and
       NEXA_BLUR.height == screenHeight and
       NEXA_BLUR.textureA ~= nil and NEXA_BLUR.textureB ~= nil and
       NEXA_BLUR.surfaceA ~= nil and NEXA_BLUR.surfaceB ~= nil and
       NEXA_BLUR.shader ~= nil and NEXA_BLUR.stateBlock ~= nil then
        return true
    end

    nexaBlurRelease()
    NEXA_BLUR.device = device

    if not nexaBlurCompileShader(device) then
        NEXA_BLUR.retryAt = os.clock() + 3.0
        return false
    end

    NEXA_BLUR.textureA, NEXA_BLUR.surfaceA = nexaBlurCreateTexture(device, blurWidth, blurHeight)
    NEXA_BLUR.textureB, NEXA_BLUR.surfaceB = nexaBlurCreateTexture(device, blurWidth, blurHeight)
    if NEXA_BLUR.textureA == nil or NEXA_BLUR.textureB == nil or
       NEXA_BLUR.surfaceA == nil or NEXA_BLUR.surfaceB == nil then
        NEXA_BLUR.lastError = 'Could not create DirectX blur render targets'
        NEXA_BLUR.retryAt = os.clock() + 3.0
        nexaBlurRelease()
        return false
    end

    local output = ffi.new('void*[1]')
    local createStateBlock = nexaBlurMethod(
        device, 59,
        'long (__stdcall*)(void*, int, void**)'
    )
    if not createStateBlock then
        NEXA_BLUR.lastError = 'IDirect3DDevice9::CreateStateBlock is unavailable'
        nexaBlurRelease()
        return false
    end

    local ok, hr = pcall(createStateBlock, device, 1, output)
    if not ok or tonumber(hr) < 0 or output[0] == nil then
        NEXA_BLUR.lastError = 'CreateStateBlock failed'
        NEXA_BLUR.retryAt = os.clock() + 3.0
        nexaBlurRelease()
        return false
    end

    NEXA_BLUR.stateBlock    = output[0]
    NEXA_BLUR.width         = screenWidth
    NEXA_BLUR.height        = screenHeight
    NEXA_BLUR.blurWidth     = blurWidth
    NEXA_BLUR.blurHeight    = blurHeight
    NEXA_BLUR.viewport      = NEXA_BLUR.viewport      or ffi.new('NexaBlurViewport[1]')
    NEXA_BLUR.blurViewport  = NEXA_BLUR.blurViewport  or ffi.new('NexaBlurViewport[1]')
    NEXA_BLUR.scissor       = NEXA_BLUR.scissor       or ffi.new('NexaBlurRect[1]')
    NEXA_BLUR.constants     = NEXA_BLUR.constants     or ffi.new('float[4]')
    NEXA_BLUR.vertices      = NEXA_BLUR.vertices      or ffi.new('NexaBlurVertex[4]')
    NEXA_BLUR.initialized   = true
    NEXA_BLUR.lastError     = nil
    return true
end

function nexaBlurSetRenderState(state, value)
    local fn = nexaBlurMethod(NEXA_BLUR.device, 57, 'long (__stdcall*)(void*, int, unsigned long)')
    if fn then pcall(fn, NEXA_BLUR.device, state, value) end
end

function nexaBlurSetSamplerState(stage, state, value)
    local fn = nexaBlurMethod(NEXA_BLUR.device, 69, 'long (__stdcall*)(void*, unsigned long, int, unsigned long)')
    if fn then pcall(fn, NEXA_BLUR.device, stage, state, value) end
end

function nexaBlurSetTextureStageState(stage, state, value)
    local fn = nexaBlurMethod(NEXA_BLUR.device, 67, 'long (__stdcall*)(void*, unsigned long, int, unsigned long)')
    if fn then pcall(fn, NEXA_BLUR.device, stage, state, value) end
end

function nexaBlurSetTexture(texture)
    local fn = nexaBlurMethod(NEXA_BLUR.device, 65, 'long (__stdcall*)(void*, unsigned long, void*)')
    if fn then pcall(fn, NEXA_BLUR.device, 0, texture) end
end

function nexaBlurSetPixelShader(shader)
    local fn = nexaBlurMethod(NEXA_BLUR.device, 107, 'long (__stdcall*)(void*, void*)')
    if fn then pcall(fn, NEXA_BLUR.device, shader) end
end

function nexaBlurSetViewport(width, height)
    NEXA_BLUR.blurViewport[0].X = 0
    NEXA_BLUR.blurViewport[0].Y = 0
    NEXA_BLUR.blurViewport[0].Width  = width
    NEXA_BLUR.blurViewport[0].Height = height
    NEXA_BLUR.blurViewport[0].MinZ = 0.0
    NEXA_BLUR.blurViewport[0].MaxZ = 1.0
    local fn = nexaBlurMethod(NEXA_BLUR.device, 47, 'long (__stdcall*)(void*, const NexaBlurViewport*)')
    if fn then pcall(fn, NEXA_BLUR.device, NEXA_BLUR.blurViewport) end
end

function nexaBlurDrawQuad(width, height, alpha)
    local a = math.max(0, math.min(255, math.floor((tonumber(alpha) or 1.0) * 255 + 0.5)))
    local color = a * 16777216 + 16777215
    local vertices = NEXA_BLUR.vertices

    vertices[0].x = -0.5;          vertices[0].y = -0.5
    vertices[1].x = width - 0.5;   vertices[1].y = -0.5
    vertices[2].x = -0.5;          vertices[2].y = height - 0.5
    vertices[3].x = width - 0.5;   vertices[3].y = height - 0.5

    for i = 0, 3 do
        vertices[i].z = 0.0
        vertices[i].rhw = 1.0
        vertices[i].color = color
    end

    vertices[0].u = 0.0; vertices[0].v = 0.0
    vertices[1].u = 1.0; vertices[1].v = 0.0
    vertices[2].u = 0.0; vertices[2].v = 1.0
    vertices[3].u = 1.0; vertices[3].v = 1.0

    local setVertexShader = nexaBlurMethod(NEXA_BLUR.device, 92, 'long (__stdcall*)(void*, void*)')
    if setVertexShader then pcall(setVertexShader, NEXA_BLUR.device, nil) end

    local setFVF = nexaBlurMethod(NEXA_BLUR.device, 89, 'long (__stdcall*)(void*, unsigned long)')
    if setFVF then pcall(setFVF, NEXA_BLUR.device, 0x00000144) end

    local drawPrimitiveUP = nexaBlurMethod(
        NEXA_BLUR.device, 83,
        'long (__stdcall*)(void*, int, unsigned int, const void*, unsigned int)'
    )
    if drawPrimitiveUP then
        pcall(drawPrimitiveUP, NEXA_BLUR.device, 5, 2, vertices, ffi.sizeof('NexaBlurVertex'))
    end
end

function nexaBlurPass(sourceTexture, destinationSurface, offsetX, offsetY)
    local setRenderTarget = nexaBlurMethod(
        NEXA_BLUR.device, 37,
        'long (__stdcall*)(void*, unsigned long, void*)'
    )
    if not setRenderTarget then return false end
    local ok, hr = pcall(setRenderTarget, NEXA_BLUR.device, 0, destinationSurface)
    if not ok or tonumber(hr) < 0 then return false end

    nexaBlurSetViewport(NEXA_BLUR.blurWidth, NEXA_BLUR.blurHeight)
    nexaBlurSetRenderState(174, 0)
    nexaBlurSetRenderState(27, 0)
    nexaBlurSetTexture(sourceTexture)
    nexaBlurSetPixelShader(NEXA_BLUR.shader)

    NEXA_BLUR.constants[0] = offsetX
    NEXA_BLUR.constants[1] = offsetY
    NEXA_BLUR.constants[2] = 0.0
    NEXA_BLUR.constants[3] = 0.0

    local setConstants = nexaBlurMethod(
        NEXA_BLUR.device, 109,
        'long (__stdcall*)(void*, unsigned int, const float*, unsigned int)'
    )
    if setConstants then
        pcall(setConstants, NEXA_BLUR.device, 0, NEXA_BLUR.constants, 1)
    end

    nexaBlurDrawQuad(NEXA_BLUR.blurWidth, NEXA_BLUR.blurHeight, 1.0)
    return true
end

function nexaBlurSetScissor(x1, y1, x2, y2)
    x1 = math.max(0, math.min(NEXA_BLUR.width,  math.floor(x1)))
    y1 = math.max(0, math.min(NEXA_BLUR.height, math.floor(y1)))
    x2 = math.max(0, math.min(NEXA_BLUR.width,  math.ceil(x2)))
    y2 = math.max(0, math.min(NEXA_BLUR.height, math.ceil(y2)))
    if x2 <= x1 or y2 <= y1 then return false end

    NEXA_BLUR.scissor[0].left   = x1
    NEXA_BLUR.scissor[0].top    = y1
    NEXA_BLUR.scissor[0].right  = x2
    NEXA_BLUR.scissor[0].bottom = y2

    local setScissor = nexaBlurMethod(
        NEXA_BLUR.device, 75,
        'long (__stdcall*)(void*, const NexaBlurRect*)'
    )
    if not setScissor then return false end
    local ok, hr = pcall(setScissor, NEXA_BLUR.device, NEXA_BLUR.scissor)
    return ok and tonumber(hr) >= 0
end

function nexaBlurCompositeRoundedSolid(x1, y1, x2, y2, radius, alpha)
    local height = y2 - y1
    local width  = x2 - x1
    if width <= 1 or height <= 1 or alpha <= 0.001 then return end

    radius = math.max(0, math.floor(tonumber(radius) or 0))
    radius = math.min(radius, math.floor(width * 0.5), math.floor(height * 0.5))
    if radius <= 1 then
        if nexaBlurSetScissor(x1, y1, x2, y2) then
            nexaBlurDrawQuad(NEXA_BLUR.width, NEXA_BLUR.height, alpha)
        end
        return
    end

    if nexaBlurSetScissor(x1, y1 + radius, x2, y2 - radius) then
        nexaBlurDrawQuad(NEXA_BLUR.width, NEXA_BLUR.height, alpha)
    end

    for row = 0, radius - 1 do
        local dy = radius - row - 0.5
        local inside = math.sqrt(math.max(0.0, radius * radius - dy * dy))
        local inset  = math.max(0, math.ceil(radius - inside))
        local left   = x1 + inset
        local right  = x2 - inset

        if nexaBlurSetScissor(left, y1 + row, right, y1 + row + 1) then
            nexaBlurDrawQuad(NEXA_BLUR.width, NEXA_BLUR.height, alpha)
        end
        if nexaBlurSetScissor(left, y2 - row - 1, right, y2 - row) then
            nexaBlurDrawQuad(NEXA_BLUR.width, NEXA_BLUR.height, alpha)
        end
    end
end

function nexaBlurCompositeRounded(region)
    local x1 = tonumber(region.x1) or 0
    local y1 = tonumber(region.y1) or 0
    local x2 = tonumber(region.x2) or 0
    local y2 = tonumber(region.y2) or 0
    local radius = math.max(0, math.floor(tonumber(region.radius) or 0))
    local alpha  = math.max(0.0, math.min(1.0, tonumber(region.alpha) or 1.0))
    local width  = x2 - x1
    local height = y2 - y1
    if width <= 1 or height <= 1 or alpha <= 0.001 then return end

    local fade = math.max(0, math.floor(tonumber(region.fade) or 0))
    fade = math.min(fade, math.floor(width * 0.25), math.floor(height * 0.25), 24)
    if fade <= 1 then
        nexaBlurCompositeRoundedSolid(x1, y1, x2, y2, radius, alpha)
        return
    end

    local steps = math.max(3, math.min(8, math.floor(tonumber(region.fadeSteps) or 6)))
    local edgeStrength = math.max(0.04, math.min(0.60, tonumber(region.fadeEdgeAlpha) or 0.18))
    local previousTarget = 0.0

    for index = 0, steps - 1 do
        local t = index / (steps - 1)
        local smooth = t * t * (3.0 - 2.0 * t)
        local target = alpha * (edgeStrength + (1.0 - edgeStrength) * smooth)
        local denominator = math.max(0.001, 1.0 - previousTarget)
        local layerAlpha = math.max(0.0, math.min(1.0, (target - previousTarget) / denominator))
        local inset = math.floor(fade * t + 0.5)
        local layerRadius = math.max(2, radius - math.floor(inset * 0.55))

        nexaBlurCompositeRoundedSolid(
            x1 + inset, y1 + inset,
            x2 - inset, y2 - inset,
            layerRadius, layerAlpha
        )
        previousTarget = target
    end
end

function nexaBlurCollectRegions()
    local regions = {}
    local g = NEXA_GLASS
    if not g or not g.enabled[0] then return regions end
    if not bool.WinState or not bool.WinState[0] then return regions end
    local panel = g.blurRect
    if not panel then return regions end

    local ds = math.max(2, math.min(8, math.floor(g.blurPixels[0] + 0.5)))
    local it = math.max(1, math.min(4, math.floor(g.iterations[0] + 0.5)))
    if NEXA_BLUR.downsample ~= ds or NEXA_BLUR.iterations ~= it then
        if NEXA_BLUR.downsample ~= ds then
            NEXA_BLUR.initialized = false
        end
        NEXA_BLUR.downsample = ds
        NEXA_BLUR.iterations = it
    end

    regions[1] = {
        x1 = panel.x1,
        y1 = panel.y1,
        x2 = panel.x2,
        y2 = panel.y2,
        radius        = math.max(0, math.floor(g.radius[0] + 0.5)),
        fade          = math.max(0, math.floor(g.depth[0] + 0.5)),
        fadeSteps     = math.max(3, math.min(8, math.floor(g.fadeSteps[0] + 0.5))),
        fadeEdgeAlpha = math.max(0.04, math.min(0.60, g.edgeAlpha[0])),
        alpha         = math.max(0.05, math.min(1.0, g.alpha[0])),
    }
    return regions
end

function nexaBlurShouldRender()
    if not NEXA_BLUR.enabled or NEXA_BLUR.unsupported then return false end
    return #nexaBlurCollectRegions() > 0
end

function nexaBlurRenderInternal()
    local regions = nexaBlurCollectRegions()
    if #regions == 0 then return true end
    if not nexaBlurCreateResources() then return false end

    local device = NEXA_BLUR.device
    local capture = nexaBlurMethod(NEXA_BLUR.stateBlock, 4, 'long (__stdcall*)(void*)')
    local apply   = nexaBlurMethod(NEXA_BLUR.stateBlock, 5, 'long (__stdcall*)(void*)')
    if capture then pcall(capture, NEXA_BLUR.stateBlock) end

    local renderTargetOutput = ffi.new('void*[1]')
    local depthOutput        = ffi.new('void*[1]')
    local getRenderTarget = nexaBlurMethod(device, 38, 'long (__stdcall*)(void*, unsigned long, void**)')
    local getDepth        = nexaBlurMethod(device, 40, 'long (__stdcall*)(void*, void**)')
    local setRenderTarget = nexaBlurMethod(device, 37, 'long (__stdcall*)(void*, unsigned long, void*)')
    local setDepth        = nexaBlurMethod(device, 39, 'long (__stdcall*)(void*, void*)')
    local getViewport     = nexaBlurMethod(device, 48, 'long (__stdcall*)(void*, NexaBlurViewport*)')
    local setViewport     = nexaBlurMethod(device, 47, 'long (__stdcall*)(void*, const NexaBlurViewport*)')
    local stretchRect     = nexaBlurMethod(device, 34, 'long (__stdcall*)(void*, void*, const NexaBlurRect*, void*, const NexaBlurRect*, int)')

    if not getRenderTarget or not setRenderTarget or not getViewport or not setViewport or not stretchRect then
        if apply then pcall(apply, NEXA_BLUR.stateBlock) end
        return false
    end

    local ok, hr = pcall(getRenderTarget, device, 0, renderTargetOutput)
    if not ok or tonumber(hr) < 0 or renderTargetOutput[0] == nil then
        if apply then pcall(apply, NEXA_BLUR.stateBlock) end
        return false
    end

    local backbuffer = renderTargetOutput[0]
    local depthSurface = nil
    if getDepth then
        local depthOk, depthHr = pcall(getDepth, device, depthOutput)
        if depthOk and tonumber(depthHr) >= 0 then depthSurface = depthOutput[0] end
    end

    pcall(getViewport, device, NEXA_BLUR.viewport)
    if setDepth then pcall(setDepth, device, nil) end

    ok, hr = pcall(stretchRect, device, backbuffer, nil, NEXA_BLUR.surfaceA, nil, 2)
    if not ok or tonumber(hr) < 0 then
        if setRenderTarget then pcall(setRenderTarget, device, 0, backbuffer) end
        if setDepth then pcall(setDepth, device, depthSurface) end
        pcall(setViewport, device, NEXA_BLUR.viewport)
        if apply then pcall(apply, NEXA_BLUR.stateBlock) end
        nexaBlurReleaseCom(depthSurface)
        nexaBlurReleaseCom(backbuffer)
        return false
    end

    nexaBlurSetRenderState(7, 0)
    nexaBlurSetRenderState(14, 0)
    nexaBlurSetRenderState(22, 1)
    nexaBlurSetRenderState(28, 0)
    nexaBlurSetRenderState(137, 0)
    nexaBlurSetRenderState(168, 0x0000000F)
    nexaBlurSetSamplerState(0, 1, 3)
    nexaBlurSetSamplerState(0, 2, 3)
    nexaBlurSetSamplerState(0, 5, 2)
    nexaBlurSetSamplerState(0, 6, 2)
    nexaBlurSetSamplerState(0, 7, 0)

    local iterations = math.max(1, math.min(4, math.floor(tonumber(NEXA_BLUR.iterations) or 2)))
    for _ = 1, iterations do
        if not nexaBlurPass(NEXA_BLUR.textureA, NEXA_BLUR.surfaceB, 1.0 / NEXA_BLUR.blurWidth, 0.0) then break end
        if not nexaBlurPass(NEXA_BLUR.textureB, NEXA_BLUR.surfaceA, 0.0, 1.0 / NEXA_BLUR.blurHeight) then break end
    end

    pcall(setRenderTarget, device, 0, backbuffer)
    if setDepth then pcall(setDepth, device, depthSurface) end
    pcall(setViewport, device, NEXA_BLUR.viewport)

    nexaBlurSetPixelShader(nil)
    nexaBlurSetTexture(NEXA_BLUR.textureA)
    nexaBlurSetRenderState(7, 0)
    nexaBlurSetRenderState(14, 0)
    nexaBlurSetRenderState(22, 1)
    nexaBlurSetRenderState(27, 1)
    nexaBlurSetRenderState(19, 5)
    nexaBlurSetRenderState(20, 6)
    nexaBlurSetRenderState(174, 1)
    nexaBlurSetTextureStageState(0, 1, 4)
    nexaBlurSetTextureStageState(0, 2, 2)
    nexaBlurSetTextureStageState(0, 3, 0)
    nexaBlurSetTextureStageState(0, 4, 3)
    nexaBlurSetTextureStageState(0, 5, 2)
    nexaBlurSetTextureStageState(0, 6, 0)

    for _, region in ipairs(regions) do
        nexaBlurCompositeRounded(region)
    end

    nexaBlurSetRenderState(174, 0)
    nexaBlurSetTexture(nil)
    if apply then pcall(apply, NEXA_BLUR.stateBlock) end

    nexaBlurReleaseCom(depthSurface)
    nexaBlurReleaseCom(backbuffer)
    return true
end

function nexaBlurRender()
    if NEXA_BLUR.busy then return end
    NEXA_BLUR.busy = true
    local ok, result = pcall(nexaBlurRenderInternal)
    NEXA_BLUR.busy = false

    if not ok or result == false then
        NEXA_BLUR.lastError = ok and 'DirectX blur render pass failed' or tostring(result)
        NEXA_BLUR.retryAt   = os.clock() + 2.0
        nexaBlurRelease()
    end
end

imgui.OnFrame(nexaBlurShouldRender, function()
    nexaBlurRender()
end, function() end)

pcall(function()
    addEventHandler('onD3DDeviceLost', function() nexaBlurRelease() end)
    addEventHandler('onD3DDeviceReset', function()
        NEXA_BLUR.retryAt = 0
        NEXA_BLUR.unsupported = false
    end)
    addEventHandler('onScriptTerminate', function(scr)
        if scr == thisScript() then nexaBlurRelease() end
    end)
end)

function nexaGlassDrawPanel(dl, wpos, wsz, panel)
    if not dl or not panel then return end
    local g = NEXA_GLASS
    local x1, y1 = wpos.x, wpos.y
    local x2, y2 = wpos.x + wsz.x, wpos.y + wsz.y
    local rx = panel.x1
    local toU32 = imgui.ColorConvertFloat4ToU32
    local bg = toU32(imgui.ImVec4(0.09, 0.09, 0.10, 1.00))
    local tint = toU32(imgui.ImVec4(g.tint[0], g.tint[1], g.tint[2], g.tint[3]))
    local DC = imgui.DrawCornerFlags
    local r = math.max(0, math.min(11, math.floor(g.radius[0] + 0.5)))
    if rx > x1 + 1 then
        dl:AddRectFilled(imgui.ImVec2(x1, y1), imgui.ImVec2(rx, y2), bg, r, DC.TopLeft + DC.BottomLeft)
    end
    if rx < x2 - 1 then
        local col = NEXA_BLUR.initialized and tint or bg
        dl:AddRectFilled(imgui.ImVec2(rx, y1), imgui.ImVec2(x2, y2), col, r, DC.TopRight + DC.BottomRight)
    end
end

function nexaGlassSlider(label, buf, mn, mx)
    if imgui.SliderFloat(u8(label), buf, mn, mx) then
        NEXA_GLASS.syncIni()
        if imgui.IsItemDeactivatedAfterEdit() then saveIni() end
    end
end

function nexaGlassCopyConfig()
    local keys = {}
    for k in pairs(ini.set) do keys[#keys + 1] = tostring(k) end
    table.sort(keys)
    local lines = { 'NexaOilBot config', '----------------' }
    for _, k in ipairs(keys) do
        lines[#lines + 1] = k .. ' = ' .. tostring(ini.set[k])
    end
    local text = table.concat(lines, '\r\n')
    local copied = false
    if setClipboardText then
        copied = pcall(setClipboardText, text)
    elseif sampSetClipboardText then
        copied = pcall(sampSetClipboardText, text)
    else
        copied = pcall(function() imgui.SetClipboardText(text) end)
    end
    if copied then
        msgChat(u8'Конфиг скопирован в буфер обмена')
    else
        msgChat(u8'Не удалось скопировать конфиг')
    end
end

imgui.OnFrame(
    function() return bool.WinState[0] and NEXA_GLASS.settingsVisible[0] end,
    function()
        local nC, nV = 0, 0
        local okp, a, b = pcall(pushTheme, false)
        if okp then nC, nV = a or 0, b or 0 end

        local sx, sy = getScreenResolution()
        imgui.SetNextWindowPos(
            imgui.ImVec2(sx * 0.5, sy * 0.5),
            imgui.Cond.FirstUseEver,
            imgui.ImVec2(0.5, 0.5)
        )
        imgui.SetNextWindowSize(imgui.ImVec2(380, 540), imgui.Cond.Always)

        local flags = imgui.WindowFlags.NoCollapse + imgui.WindowFlags.NoResize
        local began = false
        local ok, res = pcall(imgui.Begin, u8('Настройки стекла##NexaGlassSettings'), NEXA_GLASS.settingsVisible, flags)
        began = ok and res

        if began then
            local status = NEXA_BLUR.unsupported and 'не поддерживается'
                or (NEXA_BLUR.initialized and 'активно' or 'инициализация...')
            imgui.Text('%s', u8('Статус блюра: ' .. status))
            if NEXA_BLUR.lastError then
                imgui.TextColored(imgui.ImVec4(1.0, 0.35, 0.35, 1.0), '%s', tostring(NEXA_BLUR.lastError))
            end
            imgui.TextDisabled('%s', u8(('Текстура: %dx%d'):format(NEXA_BLUR.blurWidth or 0, NEXA_BLUR.blurHeight or 0)))
            imgui.Separator()

            if imgui.Checkbox(u8'Включить стекло', NEXA_GLASS.enabled) then
                NEXA_GLASS.syncIni()
                saveIni()
            end

            nexaGlassSlider('Прозрачность блюра', NEXA_GLASS.alpha, 0.10, 1.00)
            nexaGlassSlider('Глубина края', NEXA_GLASS.depth, 0.0, 32.0)
            nexaGlassSlider('Размытие (пикс.)', NEXA_GLASS.blurPixels, 2.0, 8.0)
            nexaGlassSlider('Итерации', NEXA_GLASS.iterations, 1.0, 4.0)
            nexaGlassSlider('Радиус углов', NEXA_GLASS.radius, 0.0, 24.0)
            nexaGlassSlider('Сила края', NEXA_GLASS.edgeAlpha, 0.04, 0.60)
            nexaGlassSlider('Шаги края', NEXA_GLASS.fadeSteps, 3.0, 8.0)
            nexaGlassSlider('Прозрачность карточек', NEXA_GLASS.cardAlpha, 0.15, 1.00)

            imgui.Separator()
            local flags4 = 0
            if imgui.ColorEditFlags then
                if imgui.ColorEditFlags.AlphaBar then flags4 = flags4 + imgui.ColorEditFlags.AlphaBar end
                if imgui.ColorEditFlags.AlphaPreview then flags4 = flags4 + imgui.ColorEditFlags.AlphaPreview end
            end
            if imgui.ColorEdit4(u8'Цвет стекла', NEXA_GLASS.tint, flags4) then
                NEXA_GLASS.syncIni()
                if imgui.IsItemDeactivatedAfterEdit() then saveIni() end
            end

            imgui.Separator()
            if imgui.Button(u8'Сбросить настройки', imgui.ImVec2(-1, 30)) then
                NEXA_GLASS.enabled[0] = true
                NEXA_GLASS.alpha[0] = 0.88
                NEXA_GLASS.depth[0] = 14
                NEXA_GLASS.blurPixels[0] = 4
                NEXA_GLASS.iterations[0] = 2
                NEXA_GLASS.radius[0] = 11
                NEXA_GLASS.edgeAlpha[0] = 0.16
                NEXA_GLASS.fadeSteps[0] = 6
                NEXA_GLASS.cardAlpha[0] = 0.62
                NEXA_GLASS.tint[0], NEXA_GLASS.tint[1], NEXA_GLASS.tint[2], NEXA_GLASS.tint[3] =
                    0.58, 0.66, 0.86, 0.28
                NEXA_GLASS.syncIni()
                saveIni()
            end
            if imgui.Button(u8'Закрыть', imgui.ImVec2(-1, 30)) then
                NEXA_GLASS.settingsVisible[0] = false
            end
            imgui.End()
        end

        if nC > 0 then pcall(imgui.PopStyleColor, nC) end
        if nV > 0 then pcall(imgui.PopStyleVar, nV) end
    end)

function onWindowMessage(msg,wparam,lparam)
    if not bool.WinState[0] then hotkeyCapture = false end
    if hotkeyEscapeUp and msg == 0x101 and wparam == 0x1B then
        hotkeyEscapeUp = false
        consumeWindowMessage(true, false)
        return
    end
    if hotkeyCapture and bool.WinState[0] then
        local key
        if (msg == 0x100 or msg == 0x104) and bit.band(lparam, 0x40000000) == 0 then
            key = wparam
        elseif msg == 0x201 then key = 0x01
        elseif msg == 0x204 then key = 0x02
        elseif msg == 0x207 then key = 0x04
        elseif msg == 0x20B then key = bit.rshift(wparam, 16) == 1 and 0x05 or 0x06
        end
        if key and key >= 1 and key <= 255 then
            hotkeyCapture = false
            if key == 0x1B then
                hotkeyEscapeUp = true
            else
                ini.set.hotkeyCode = key
                saveIni()
            end
            consumeWindowMessage(true, false)
            return
        end
    end
    if wparam==0x1B and not isPauseMenuActive() then
        if bool.WinState[0] then
            consumeWindowMessage(true,false)
            if msg==0x101 then bool.WinState[0]=false; hotkeyCapture=false end
        end
    end
end

function sampev.onTogglePlayerControllable(controllable)
    OWN.frozen = not (controllable == true or controllable == 1)
    OWN.frozenAt = os.clock()
    print('[NexaOilBot] сервер: controllable=' .. tostring(controllable))
end

function OWN.isFrozen()
    return OWN.frozen and os.clock() - (OWN.frozenAt or 0) < 30
end

function OWN.serverOverride(name)
    print('[NexaOilBot] сервер: ' .. name .. ', state=' .. tostring(CYCLE.state) .. ', ap=' .. tostring(AP.active))
    if CYCLE.enabled or AP.active then
        pcall(AP_Stop, true)
        CYCLE_Stop('{FF634F}Сервер переместил вас (' .. name .. '), бот остановлен')
    end
end
function sampev.onSetPlayerPos() OWN.serverOverride('SetPlayerPos') end
function sampev.onSetVehiclePosition() OWN.serverOverride('SetVehiclePos') end
function OWN.releaseExitKeys()
    for _, key in ipairs({0, 1, 14, 15, 16, 21}) do
        pcall(setGameKeyState, key, 0)
    end
end

function sampev.onRemovePlayerFromVehicle()
    local exit = OWN.menuExit
    if OWN.exitCurrent and OWN.exitCurrent(exit) then
        exit.stable = nil
        exit.events = (exit.events or 0) + 1
        OWN.releaseExitKeys()
        print(("[NexaOilBot] Высадка: RemoveFromVehicle #%d, %.2f с"):format(
            exit.events, os.clock() - (exit.started or os.clock())))
        return
    end
    if CYCLE.enabled and OWN.expectedVehicleExit then
        OWN.expectedVehicleExit = false
        OWN.vehicleExitEventAt = os.clock()
        OWN.releaseExitKeys()
        print('[NexaOilBot] RemoveFromVehicle: ожидаемый выход')
        return
    end
    if CYCLE.enabled or AP.active then
        print('[NexaOilBot] RemoveFromVehicle: неожиданный, state=' .. tostring(CYCLE.state))
    end
end

function onScriptTerminate(script, quitGame)
    if script ~= thisScript() then return end
    OWN.menuExit = nil
    pcall(OWN.phantomOff)
    releaseMenuKey()
    windowKeys.release()
    clearDoorTask()
    if CYCLE.barrelCount > 0 or CYCLE.state ~= "idle" then
        ini.set.lastRig = CYCLE.rig and CYCLE.rig.bizNumber or 0
        ini.set.lastState = CYCLE.state
        saveIni()
    end
    if CYCLE.enabled or AP.active or (ap and ap.on) then
        AP_Stop(true)
    end
end
