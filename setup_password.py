"""
DREAM Tracker — Setup password
==============================

Esegui UNA VOLTA per impostare la tua password.

Uso:
    python setup_password.py

Lo script:
1. Chiede una password
2. Genera l'hash SHA-256
3. Sostituisce __PLACEHOLDER_HASH__ in login.html

Per cambiare password in futuro: rilancia questo script.
"""

import hashlib
import getpass
import os
import re
import sys

LOGIN_FILE = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'login.html')

def main():
    if not os.path.exists(LOGIN_FILE):
        print(f'ERRORE: {LOGIN_FILE} non trovato')
        sys.exit(1)

    print()
    print('═' * 60)
    print('  DREAM Tracker — Setup password')
    print('═' * 60)
    print()
    print('  Imposta la password per accedere alla PWA.')
    print('  Per cambiarla in futuro, rilancia questo script.')
    print()

    while True:
        pwd1 = getpass.getpass('  Password: ').strip()
        if len(pwd1) < 6:
            print('  ⚠ La password deve essere lunga almeno 6 caratteri.')
            continue
        pwd2 = getpass.getpass('  Conferma : ').strip()
        if pwd1 != pwd2:
            print('  ⚠ Le password non coincidono.')
            continue
        break

    h = hashlib.sha256(pwd1.encode('utf-8')).hexdigest()

    with open(LOGIN_FILE, 'r', encoding='utf-8') as f:
        content = f.read()

    # Sostituisci PLACEHOLDER o hash precedente
    pattern = r"const PASSWORD_HASH = '[^']+';"
    new_line = f"const PASSWORD_HASH = '{h}';"

    if "PASSWORD_HASH" not in content:
        print('  ⚠ login.html non contiene la riga PASSWORD_HASH — modificalo manualmente.')
        sys.exit(1)

    content = re.sub(pattern, new_line, content)

    with open(LOGIN_FILE, 'w', encoding='utf-8') as f:
        f.write(content)

    print()
    print(f'  ✓ Password configurata in login.html')
    print(f'    Hash: {h[:16]}…')
    print()
    print('  Prossimo passo: push del repo per pubblicare le modifiche.')
    print()

if __name__ == '__main__':
    main()
