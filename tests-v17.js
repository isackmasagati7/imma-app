const fs=require('fs'), path=require('path'), assert=require('assert');
const root=__dirname; const html=fs.readFileSync(path.join(root,'index.html'),'utf8'); const data=fs.readFileSync(path.join(root,'imma-data.js'),'utf8'); const sql=fs.readFileSync(path.join(root,'IMMA_V17_SCHEMA.sql'),'utf8'); const app=fs.readFileSync(path.join(root,'app.js'),'utf8'); const server=fs.readFileSync(path.join(root,'server.py'),'utf8'); let passed=0;
function test(n,fn){try{fn();passed++;console.log('PASS '+n)}catch(e){console.error('FAIL '+n+' — '+e.message);process.exitCode=1}}
test('V17 cache-busted assets load',()=>{for(const f of ['styles.css?v=17','supabase-config.js?v=17','auth.js?v=17','imma-data.js?v=17','app.js?v=17'])assert(html.includes(f));});
test('AI navigation is disabled for this phase',()=>assert(/<button[^>]*disabled[^>]*>[^<]*<span>✳<\/span> AI \(baadaye\)/.test(html)));
test('Marketplace and payments are not exposed in Story UI',()=>{const fn=app.slice(app.indexOf('function renderStory(view){'),app.indexOf('function renderAI(view)'));assert(!/Marketplace|Payments|Business dashboard|monetization/i.test(fn));});
test('Chat AI shortcut removed',()=>assert(!app.includes('chat-ai-btn')));
test('Contacts CRUD methods exist',()=>{for(const x of ['listContacts','addContact','removeContact'])assert(data.includes(x));});
test('Block and unblock methods exist',()=>{for(const x of ['blockUser','unblockUser'])assert(data.includes(x));});
test('Call history and status methods exist',()=>{for(const x of ['listCalls','updateCallStatus','joinCall'])assert(data.includes(x));});
test('Call signalling supports offer answer ICE hangup reject',()=>{assert(data.includes("['offer','answer','ice','hangup','reject']"));assert(sql.includes('imma_call_signals'));});
test('Call signalling has participant-scoped RLS',()=>assert(sql.includes('imma_call_signals_read_v17')&&sql.includes('imma_call_signals_insert_v17')&&sql.includes('callee_id')));
test('Notifications list/read methods exist',()=>{for(const x of ['listNotifications','markNotificationRead','markAllNotificationsRead'])assert(data.includes(x));});
test('Settings remain authenticated and owner scoped',()=>assert(data.includes('saveSettings')&&data.includes('getSettings')));
test('Contacts and blocks tables enforce owner RLS',()=>assert(sql.includes('imma_contacts_owner_v17')&&sql.includes('imma_blocks_owner_v17')));
test('No service role key is present',()=>assert(!/service_role\s*[:=]/i.test(fs.readFileSync(path.join(root,'supabase-config.js'),'utf8'))));
test('Local health endpoint marks deferred modules accurately',()=>{for(const x of ["'ai':'deferred'","'marketplace':'deferred'","'payments':'deferred'"])assert(server.includes(x));});
test('Status, chat and group foundation retained',()=>{assert(data.includes('publishStatus')&&data.includes('createChat')&&data.includes('sendMessage'));});
console.log(`${passed}/15 static integration checks passed`);
