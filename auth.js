'use strict';
(() => {
  const $ = (id) => document.getElementById(id);
  const screen = $('auth-screen');
  const app = $('imma-app');
  const form = $('auth-form');
  let mode = 'login';
  let supabase = null;
  const setMessage = (message, error=false) => { const el=$('auth-message'); el.textContent=message||''; el.classList.toggle('error',!!error); };
  const setMode = (next) => {
    mode=next;
    const signup=mode==='signup', reset=mode==='reset';
    $('auth-title').textContent=signup?'Tengeneza akaunti':reset?'Weka upya password':'Karibu tena';
    $('auth-description').textContent=signup?'Jisajili kwa kutumia barua pepe na password.':reset?'Tutakutumia kiungo cha kuweka password mpya.':'Ingia kwenye akaunti yako ya IMMA.';
    $('auth-name-row').hidden=!signup;
    $('auth-password-row').hidden=reset;
    $('auth-confirm-row').hidden=!signup;
    $('auth-password').required=!reset;
    $('auth-confirm').required=signup;
    $('auth-submit').textContent=signup?'Jisajili':reset?'Tuma kiungo':'Ingia';
    $('auth-toggle').hidden=reset;
    $('auth-toggle').textContent=signup?'Tayari una akaunti? Ingia':'Tengeneza akaunti mpya';
    $('auth-forgot').hidden=signup||reset;
    $('auth-password').autocomplete=signup?'new-password':'current-password';
    setMessage('');
  };
  const showApp = (user) => {
    screen.hidden=true; app.hidden=false;
    const email=user?.email||'';
    const mini=document.querySelector('.profile-mini');
    if(mini){const b=mini.querySelector('b');const small=mini.querySelector('small');if(b)b.textContent=user?.user_metadata?.display_name||email.split('@')[0]||'IMMA User';if(small)small.textContent=email;}
    window.dispatchEvent(new CustomEvent('imma:authenticated',{detail:{user}}));
  };
  const showAuth = () => { app.hidden=true; screen.hidden=false; setMode('login'); };
  async function init(){
    if(!window.supabase?.createClient){setMessage('Imeshindikana kupakia Supabase SDK. Hakikisha una internet kisha refresh ukurasa.',true);return;}
    const url=window.IMMA_SUPABASE_URL, key=window.IMMA_SUPABASE_PUBLISHABLE_KEY;
    if(!url||!key){setMessage('Mipangilio ya Supabase haijakamilika.',true);return;}
    supabase=window.supabase.createClient(url,key,{auth:{persistSession:true,autoRefreshToken:true,detectSessionInUrl:true}});
    const {data,error}=await supabase.auth.getSession();
    if(error){setMessage('Imeshindikana kuthibitisha session: '+error.message,true);return;}
    if(data.session)showApp(data.session.user);else showAuth();
    supabase.auth.onAuthStateChange((event,session)=>{
      if(session?.user)showApp(session.user);
      else if(event==='SIGNED_OUT')showAuth();
      if(event==='PASSWORD_RECOVERY'){
        setMode('new-password');
        $('auth-title').textContent='Weka password mpya';
        $('auth-description').textContent='Chagua password mpya ya akaunti yako.';
        $('auth-password-row').hidden=false;$('auth-password').required=true;
        $('auth-confirm-row').hidden=false;$('auth-confirm').required=true;
        $('auth-submit').textContent='Hifadhi password';
        $('auth-toggle').hidden=true;$('auth-forgot').hidden=true;
        screen.hidden=false;app.hidden=true;
      }
    });
  }
  $('auth-toggle').addEventListener('click',()=>setMode(mode==='signup'?'login':'signup'));
  $('auth-forgot').addEventListener('click',()=>setMode('reset'));
  $('auth-signout').addEventListener('click',async()=>{if(!supabase)return;const {error}=await supabase.auth.signOut();if(error)alert('Imeshindikana kutoka: '+error.message);});
  form.addEventListener('submit',async(e)=>{
    e.preventDefault(); if(!supabase){setMessage('Supabase haijaunganishwa. Refresh ukurasa ukiwa na internet.',true);return;}
    const email=$('auth-email').value.trim(), password=$('auth-password').value;
    const btn=$('auth-submit');btn.disabled=true;setMessage('Tafadhali subiri...');
    try{
      let result;
      if(mode==='signup'){
        if(password!==$('auth-confirm').value){setMessage('Password hazifanani.',true);return;}
        result=await supabase.auth.signUp({email,password,options:{emailRedirectTo:window.location.origin+window.location.pathname,data:{display_name:$('auth-name').value.trim()}}});
        if(result.error)throw result.error;
        if(result.data.session)showApp(result.data.user);else setMessage('Usajili umefanikiwa. Fungua email yako na bonyeza kiungo cha uthibitishaji kabla ya kuingia.');
      } else if(mode==='reset'){
        result=await supabase.auth.resetPasswordForEmail(email,{redirectTo:window.location.origin+window.location.pathname});
        if(result.error)throw result.error;
        setMessage('Kama akaunti ipo, utapokea email yenye kiungo cha kuweka upya password.');
      } else if(mode==='new-password'){
        if(password!==$('auth-confirm').value){setMessage('Password hazifanani.',true);return;}
        result=await supabase.auth.updateUser({password});if(result.error)throw result.error;
        setMessage('Password imebadilishwa. Unaweza kuendelea kutumia IMMA.');showApp(result.data.user);
      } else {
        result=await supabase.auth.signInWithPassword({email,password});if(result.error)throw result.error;showApp(result.data.user);
      }
    }catch(err){setMessage(err?.message||'Hitilafu imetokea. Jaribu tena.',true);}
    finally{btn.disabled=false;}
  });
  window.IMMA_AUTH={getClient:()=>supabase};
  init().catch(err=>setMessage(err.message||'Hitilafu ya kuanzisha authentication.',true));
})();
