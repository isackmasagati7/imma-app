/* IMMA V17 Supabase data access layer. No service-role secrets belong in the browser. */
(() => {
  'use strict';
  const client = () => {
    const c = window.IMMA_AUTH?.getClient?.();
    if (!c) throw new Error('IMMA haijaunganishwa na Supabase. Ingia tena.');
    return c;
  };
  async function userId(){ const {data,error}=await client().auth.getUser(); if(error)throw error; if(!data.user)throw new Error('Tafadhali ingia kwanza.'); return data.user.id; }
  async function result(q){ const {data,error}=await q; if(error)throw error; return data; }
  const api = {
    async listChats(){const uid=await userId();return result(client().from('imma_chat_members').select('chat_id,member_role,joined_at,imma_chats(id,title,chat_type,updated_at,created_by)').eq('user_id',uid).order('joined_at',{ascending:false}));},
    async searchUsers(term){return result(client().rpc('imma_search_users',{search_term:term}));},
    async createChat({title=null,type='direct',memberIds=[]}={}){const uid=await userId();const chat=await result(client().from('imma_chats').insert({title,chat_type:type,created_by:uid}).select().single());const ids=[...new Set([uid,...memberIds])];await result(client().from('imma_chat_members').insert(ids.map(user_id=>({chat_id:chat.id,user_id,member_role:user_id===uid?'owner':'member'}))));return chat;},
    async listMessages(chatId,{limit=50}={}){return result(client().from('imma_messages').select('*').eq('chat_id',chatId).is('deleted_at',null).order('created_at',{ascending:true}).limit(limit));},
    async sendMessage(chatId,body,{type='text',mediaPath=null,replyTo=null}={}){const uid=await userId();return result(client().from('imma_messages').insert({chat_id:chatId,sender_id:uid,body:body||null,message_type:type,media_path:mediaPath,reply_to:replyTo}).select().single());},
    async editMessage(messageId,body){return result(client().from('imma_messages').update({body,edited_at:new Date().toISOString()}).eq('id',messageId).select().single());},
    async deleteMessage(messageId){return result(client().from('imma_messages').update({deleted_at:new Date().toISOString()}).eq('id',messageId).select().single());},
    removeChannel(channel){if(channel)return client().removeChannel(channel);},
    subscribeMessages(chatId,onMessage){return client().channel('imma-chat-'+chatId).on('postgres_changes',{event:'INSERT',schema:'public',table:'imma_messages',filter:'chat_id=eq.'+chatId},payload=>onMessage(payload.new)).subscribe();},
    async publishPost({type='update',body=null,mediaPath=null,audience='followers',expiresAt=null}={}){const uid=await userId();return result(client().from('imma_posts').insert({author_id:uid,post_type:type,body,media_path:mediaPath,audience,expires_at:expiresAt}).select().single());},
    async publishStatus({body=null,statusType='text',mediaPath=null,audioPath=null,audience='contacts',expiresAt}={}){const uid=await userId();const safeAudience=audience==='contacts'?'followers':audience;return result(client().from('imma_posts').insert({author_id:uid,post_type:'status',body,media_path:mediaPath,audio_path:audioPath,status_type:statusType,audience:safeAudience,expires_at:expiresAt}).select().single());},
    async listStatuses({limit=60}={}){const rows=await result(client().from('imma_posts').select('*').eq('post_type','status').gt('expires_at',new Date().toISOString()).order('created_at',{ascending:false}).limit(limit));return Promise.all(rows.map(async row=>{const out={...row};for(const key of ['media_path','audio_path']){if(out[key]){const signed=await result(client().storage.from('imma-status-media').createSignedUrl(out[key],3600));out[key.replace('_path','_url')]=signed.signedUrl;}}return out;}));},
    async publishStory({body=null,statusType='text',mediaPath=null,audioPath=null,audience='followers',expiresAt}={}){const uid=await userId();return result(client().from('imma_posts').insert({author_id:uid,post_type:'story',body,media_path:mediaPath,audio_path:audioPath,status_type:statusType,audience,expires_at:expiresAt}).select().single());},
    async listStories({limit=60}={}){const rows=await result(client().from('imma_posts').select('*').eq('post_type','story').gt('expires_at',new Date().toISOString()).order('created_at',{ascending:false}).limit(limit));return Promise.all(rows.map(async row=>{const out={...row};for(const key of ['media_path','audio_path']){if(out[key]){const signed=await result(client().storage.from('imma-status-media').createSignedUrl(out[key],3600));out[key.replace('_path','_url')]=signed.signedUrl;}}return out;}));},
    subscribeStatuses(onInsert){return client().channel('imma-status-feed').on('postgres_changes',{event:'INSERT',schema:'public',table:'imma_posts',filter:'post_type=eq.status'},payload=>onInsert(payload.new)).subscribe();},
    subscribeStories(onInsert){return client().channel('imma-story-feed').on('postgres_changes',{event:'INSERT',schema:'public',table:'imma_posts',filter:'post_type=eq.story'},payload=>onInsert(payload.new)).subscribe();},
    async uploadStatusAsset(file){const uid=await userId();const safe=String(file.name||'status-media').replace(/[^a-zA-Z0-9._-]/g,'_');const path=`${uid}/${Date.now()}-${safe}`;const {data,error}=await client().storage.from('imma-status-media').upload(path,file,{upsert:false,contentType:file.type||'application/octet-stream'});if(error)throw error;return data.path;},
    async listPosts({limit=40}={}){return result(client().from('imma_posts').select('*').neq('post_type','status').order('created_at',{ascending:false}).limit(limit));},
    async react(postId,reaction='like'){const uid=await userId();return result(client().from('imma_post_reactions').upsert({post_id:postId,user_id:uid,reaction}).select().single());},
    async comment(postId,body){const uid=await userId();return result(client().from('imma_post_comments').insert({post_id:postId,user_id:uid,body}).select().single());},
    async follow(userIdToFollow){const uid=await userId();return result(client().from('imma_follows').upsert({follower_id:uid,followed_id:userIdToFollow}).select().single());},
    async getSettings(){const uid=await userId();return result(client().from('imma_user_settings').select('settings').eq('user_id',uid).maybeSingle());},
    async saveSettings(settings){const uid=await userId();return result(client().from('imma_user_settings').upsert({user_id:uid,settings,updated_at:new Date().toISOString()}).select().single());},
    async listProducts(){return result(client().from('imma_products').select('*').eq('active',true).order('created_at',{ascending:false}));},
    async createProduct(product){const uid=await userId();return result(client().from('imma_products').insert({...product,seller_id:uid}).select().single());},
    async listContacts(){const uid=await userId();return result(client().from('imma_contacts').select('contact_id,alias,created_at').eq('user_id',uid).order('created_at',{ascending:false}));},
    async addContact(contactId,alias=null){const uid=await userId();if(contactId===uid)throw new Error('Huwezi kujiongeza kama contact.');return result(client().from('imma_contacts').upsert({user_id:uid,contact_id:contactId,alias}).select().single());},
    async removeContact(contactId){const uid=await userId();return result(client().from('imma_contacts').delete().eq('user_id',uid).eq('contact_id',contactId));},
    async blockUser(blockedId,reason=null){const uid=await userId();return result(client().from('imma_user_blocks').upsert({user_id:uid,blocked_id:blockedId,reason}).select().single());},
    async unblockUser(blockedId){const uid=await userId();return result(client().from('imma_user_blocks').delete().eq('user_id',uid).eq('blocked_id',blockedId));},
    async listCalls({limit=50}={}){const uid=await userId();return result(client().from('imma_calls').select('*,imma_call_participants(user_id,joined_at,left_at)').or(`caller_id.eq.${uid},imma_call_participants.user_id.eq.${uid}`).order('started_at',{ascending:false}).limit(limit));},
    async updateCallStatus(callId,status){if(!['ringing','active','ended','missed','failed'].includes(status))throw new Error('Call status si sahihi.');return result(client().from('imma_calls').update({status,...(status==='ended'?{ended_at:new Date().toISOString()}:{})}).eq('id',callId).select().single());},
    async joinCall(callId){const uid=await userId();return result(client().from('imma_call_participants').upsert({call_id:callId,user_id:uid,joined_at:new Date().toISOString()}).select().single());},
    async sendCallSignal(callId,toUserId,kind,payload){const uid=await userId();if(!['offer','answer','ice','hangup','reject'].includes(kind))throw new Error('Signal type si sahihi.');return result(client().from('imma_call_signals').insert({call_id:callId,from_user_id:uid,to_user_id:toUserId,signal_type:kind,payload:payload||{}}).select().single());},
    subscribeCallSignals(callId,onSignal){return client().channel('imma-call-signal-'+callId).on('postgres_changes',{event:'INSERT',schema:'public',table:'imma_call_signals',filter:'call_id=eq.'+callId},p=>onSignal(p.new)).subscribe();},
    async listNotifications({limit=40,unreadOnly=false}={}){const uid=await userId();let q=client().from('imma_notifications').select('*').eq('user_id',uid).order('created_at',{ascending:false}).limit(limit);if(unreadOnly)q=q.is('read_at',null);return result(q);},
    async markNotificationRead(id){const uid=await userId();return result(client().from('imma_notifications').update({read_at:new Date().toISOString()}).eq('id',id).eq('user_id',uid).select().single());},
    async markAllNotificationsRead(){const uid=await userId();return result(client().from('imma_notifications').update({read_at:new Date().toISOString()}).eq('user_id',uid).is('read_at',null));},
    async getSettings(){const uid=await userId();return result(client().from('imma_user_settings').select('settings').eq('user_id',uid).maybeSingle());},
    async saveSettings(settings){const uid=await userId();return result(client().from('imma_user_settings').upsert({user_id:uid,settings,updated_at:new Date().toISOString()}).select().single());},
    async createCall({chatId=null,calleeId=null,type='voice'}={}){const uid=await userId();return result(client().from('imma_calls').insert({chat_id:chatId,caller_id:uid,callee_id:calleeId,call_type:type}).select().single());},
    async upload(bucket,file,path){const uid=await userId();const safe=String(file.name||'upload').replace(/[^a-zA-Z0-9._-]/g,'_');const objectPath=path||`${uid}/${Date.now()}-${safe}`;const {data,error}=await client().storage.from(bucket).upload(objectPath,file,{upsert:false,contentType:file.type||undefined});if(error)throw error;return data;},
    removeChannel(channel){if(channel)return client().removeChannel(channel);},
    async profile(){const uid=await userId();return result(client().from('profiles').select('*').eq('id',uid).maybeSingle());}
  };
  window.IMMA_DATA=Object.freeze(api);
})();
