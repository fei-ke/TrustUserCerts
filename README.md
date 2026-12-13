# TrustUserCerts
A Magisk/KernelSU module to trust user-added certs

### Adding certificates
Install the certificate as a user certificate and restart the device.

### Removing certificates
Remove the certificate from the user store through the settings, and restart the device.

### Unmount / DenyList
This module respects root manager unmount settings so hidden apps won't see the certificate mounts:
- **KernelSU (v3.0+)**: Mounts are registered with KernelSU's custom umount. Apps with **Unmount modules** enabled will not trust user certificates; disable it for target apps that need to trust user certificates.
- **Magisk**: Apps in the enforced **DenyList** will automatically unmount this module's certificate mounts.

Thanks to [NVISOsecurity/MagiskTrustUserCerts](https://github.com/NVISOsecurity/MagiskTrustUserCerts)
