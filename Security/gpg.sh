#!/usr/bin/env bash

set -euo pipefail

# 以普通用户执行，按提示设置密钥口令。
# https://www.gnupg.org/documentation/manuals/gnupg/OpenPGP-Key-Management.html
if ! gpg --with-colons --list-config curve | grep -qi nistp521; then
    echo '当前 GnuPG 不支持 NIST P-521。' >&2
    exit 1
fi

read -rp '姓名：' name
read -rp '邮箱：' email
: "${name:?姓名不能为空}" "${email:?邮箱不能为空}"

# 主密钥仅用于认证，从本次生成的状态消息中获取指纹。
years=2
fingerprint=$(gpg --status-fd 1 --quick-generate-key "$name <$email>" nistp521 cert "${years}y" |
    awk '$1 == "[GNUPG:]" && $2 == "KEY_CREATED" {print $4}')
: "${fingerprint:?未获取到新主密钥的指纹}"

gpg --quick-add-key "$fingerprint" nistp521 sign "${years}y"
gpg --quick-add-key "$fingerprint" nistp521 encr "${years}y"

printf '\n用户：%s <%s>\n曲线：NIST P-521\n有效期：%s 年\n主密钥指纹：%s\n' "$name" "$email" "$years" "$fingerprint"
gpg --with-colons --list-secret-keys "$fingerprint" |
    while IFS=: read -r type _ _ _ key_id _ expires _ _ _ _ usage _; do
        case "$type:$usage" in
            sec:*) role=认证主密钥 ;;
            ssb:*s*) role=签名子密钥 ;;
            ssb:*e*) role=加密子密钥 ;;
            *) continue ;;
        esac
        printf '%s ID：%s  到期日期：%(%F)T\n' "$role" "$key_id" "$expires"
    done

# 可选：导出公钥，私钥备份和撤销证书请离线保管。
# gpg --armor --output publickey.asc --export "$fingerprint"
# gpg --armor --output secret-backup.asc --export-secret-keys "$fingerprint"
# GnuPG 自动生成的撤销证书位于 ${GNUPGHOME:-~/.gnupg}/openpgp-revocs.d/$fingerprint.rev
