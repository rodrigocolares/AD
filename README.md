# 🔐 Automação de Gestão de Usuários no Active Directory com PowerShell

Este projeto implementa um fluxo completo de automação para gerenciamento de contas no Active Directory, incluindo movimentação, desativação, notificação via Microsoft Teams e remoção automática após período de quarentena.

---

## 🚀 Funcionalidades

- **Movimentação automática** de usuários para a OU *Desativados* antes da desativação.
- **Desativação da conta** após a movimentação.
- **Notificação no Microsoft Teams** via Webhook sempre que um usuário é movido/desativado ou removido.
- **Remoção automática** de contas que permaneceram desativadas por mais de **20 dias**.
- **Geração de relatórios CSV**:
  - `UsuariosMovidosDesativados.csv`
  - `UsuariosRemovidos.csv`
- **Logs detalhados** de todas as ações executadas.

---

## 📁 Estrutura do Fluxo

1. Identifica usuários ativos na OU de origem.  
2. Move para a OU de quarentena (*Desativados*).  
3. Desativa a conta.  
4. Envia notificação para o Microsoft Teams.  
5. Verifica contas desativadas há mais de 20 dias.  
6. Remove contas elegíveis.  
7. Gera relatórios e logs.

---

## 🛠️ Pré-requisitos

- Windows Server com **Active Directory Module for PowerShell**.
- Permissões administrativas no AD.
- Webhook configurado no Microsoft Teams.
- PowerShell 5.1+.

---

## ▶️ Execução

```powershell
# Mover e desativar usuários
Move-And-DisableUsers

# Remover usuários após 20 dias
Remove-OldDisabledUsers
