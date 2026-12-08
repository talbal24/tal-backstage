import { createBackendModule, coreServices } from '@backstage/backend-plugin-api';
import {
  catalogProcessingExtensionPoint,
  type CatalogProcessor,
} from '@backstage/plugin-catalog-node';
import type { Entity } from '@backstage/catalog-model';
import type { LoggerService } from '@backstage/backend-plugin-api';

// The env zero plugin needs env0.com/environment-id on the entity, but with discovery by file
// the environment only exists after the discovery PR merges. Services instead declare the
// environment by name; this processor looks the ID up in env zero and adds it.
const PROJECT_ANNOTATION = 'env0.com/project-id';
const ENV_NAME_ANNOTATION = 'env0.com/environment-name';
const ENV_ID_ANNOTATION = 'env0.com/environment-id';
const ORG_ANNOTATION = 'env0.com/organization-id';

const MISS_TTL_MS = 60_000;

type Env0Environment = { id: string; name: string; organizationId: string };

class Env0EnvironmentLinkProcessor implements CatalogProcessor {
  private readonly hits = new Map<string, Env0Environment>();
  private readonly misses = new Map<string, number>();

  constructor(
    private readonly apiUrl: string,
    private readonly token: string,
    private readonly logger: LoggerService,
  ) {}

  getProcessorName() {
    return 'Env0EnvironmentLinkProcessor';
  }

  async preProcessEntity(entity: Entity): Promise<Entity> {
    const annotations = entity.metadata.annotations ?? {};
    const projectId = annotations[PROJECT_ANNOTATION];
    const name = annotations[ENV_NAME_ANNOTATION];
    if (!projectId || !name || annotations[ENV_ID_ANNOTATION]) {
      return entity;
    }

    const environment = await this.lookup(projectId, name);
    if (!environment) {
      return entity;
    }

    return {
      ...entity,
      metadata: {
        ...entity.metadata,
        annotations: {
          ...annotations,
          [ENV_ID_ANNOTATION]: environment.id,
          [ORG_ANNOTATION]: environment.organizationId,
        },
      },
    };
  }

  private async lookup(projectId: string, name: string) {
    const key = `${projectId}/${name}`;
    const hit = this.hits.get(key);
    if (hit) return hit;
    if ((this.misses.get(key) ?? 0) > Date.now()) return undefined;

    const url = `${this.apiUrl}/environments?projectId=${encodeURIComponent(projectId)}&name=${encodeURIComponent(name)}`;
    try {
      const res = await fetch(url, {
        headers: { Authorization: `Basic ${this.token}`, Accept: 'application/json' },
      });
      if (!res.ok) throw new Error(`HTTP ${res.status}`);
      const environments = (await res.json()) as Env0Environment[];
      const match = environments.find(e => e.name === name);
      if (match) {
        this.hits.set(key, match);
        this.logger.info(`Linked env zero environment ${name} (${match.id})`);
        return match;
      }
    } catch (error) {
      this.logger.warn(`env zero lookup for ${name} failed: ${error}`);
    }
    this.misses.set(key, Date.now() + MISS_TTL_MS);
    return undefined;
  }
}

export default createBackendModule({
  pluginId: 'catalog',
  moduleId: 'env0-environment-link',
  register(env) {
    env.registerInit({
      deps: {
        catalog: catalogProcessingExtensionPoint,
        config: coreServices.rootConfig,
        logger: coreServices.logger,
      },
      async init({ catalog, config, logger }) {
        catalog.addProcessor(
          new Env0EnvironmentLinkProcessor(
            config.getOptionalString('env0.apiUrl') ?? 'https://api.env0.com',
            config.getString('env0.accessToken'),
            logger,
          ),
        );
      },
    });
  },
});
