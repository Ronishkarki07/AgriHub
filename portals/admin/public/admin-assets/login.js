const form = document.querySelector('form');
const email = form.elements.username;
const savedEmail = 'agrihub.admin.email';
const password = form.elements.password;
const toggle = document.querySelector('#toggle');
const remember = document.querySelector('#remember');
const help = document.querySelector('#help');
const hint = document.querySelector('#hint');

document.querySelector('#error').hidden = !new URLSearchParams(location.search).has('error');

toggle.onclick = () => {
  const show = password.type === 'password';
  password.type = show ? 'text' : 'password';
  toggle.setAttribute('aria-label', show ? 'Hide password' : 'Show password');
  toggle.setAttribute('aria-pressed', String(show));
};
help.onclick = () => {
  hint.hidden = !hint.hidden;
  help.setAttribute('aria-expanded', String(!hint.hidden));
};

try {
  email.value = localStorage.getItem(savedEmail) || '';
  remember.checked = Boolean(email.value);
  remember.onchange = () => {
    if (!remember.checked) localStorage.removeItem(savedEmail);
  };
  form.onsubmit = () => {
    if (remember.checked) localStorage.setItem(savedEmail, email.value.trim());
  };
} catch {
  remember.disabled = true;
}
