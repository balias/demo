package com.example.demo.configs;

import org.springframework.context.annotation.Configuration;
import org.springframework.context.annotation.Profile;
import org.springframework.context.annotation.Bean;
import org.springframework.beans.factory.annotation.Value;

import lombok.extern.slf4j.Slf4j;

import com.azure.core.credential.TokenCredential;
import com.azure.identity.DefaultAzureCredentialBuilder;
import com.azure.security.keyvault.secrets.SecretClient;
import com.azure.security.keyvault.secrets.SecretClientBuilder;

@Configuration
@Slf4j
public class AzureCredentialConfig {

    /**
     * DefaultAzureCredential tries auth methods in this order:
     * 1. EnvironmentCredential (env vars — useful in CI/CD)
     * 2. WorkloadIdentityCredential (AKS pod with Managed Identity — production)
     * 3. ManagedIdentityCredential (Azure VMs, App Service)
     * 4. AzureCliCredential (local dev — uses `az login`)
     * 5. VisualStudioCodeCredential, IntelliJCredential...
     *
     * Same code runs locally (uses CLI) and in AKS (uses Managed Identity).
     * Zero secrets. Zero code changes between environments.
     */
    @Bean
    @Profile("azure")  // only active when running with azure profile
    public TokenCredential azureCredential() {
        log.info("Initialising DefaultAzureCredential");
        return new DefaultAzureCredentialBuilder().build();
    }

    /**
     * Local dev: reads the api-key from application.yml directly.
     * Production: this bean would instead fetch from Key Vault using the credential above.
     */
    @Bean
    @Profile("azure")
    public SecretClient keyVaultClient(TokenCredential credential,
                                       @Value("${azure.keyvault.uri}") String vaultUri) {
        return new SecretClientBuilder()
                .vaultUrl(vaultUri)
                .credential(credential)
                .buildClient();
    }
}