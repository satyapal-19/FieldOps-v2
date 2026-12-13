/**
 * The real API for the k6 test, built exactly as production does except that the face check always
 * passes: ONNX inference is measured separately, and this test is about the API and the database.
 * Lives under test/, so it is never in a production build.
 */
import '../../src/shared/config/load-env';
import 'reflect-metadata';
import { Test } from '@nestjs/testing';
import { AppModule } from '../../src/app.module';
import { configureApp } from '../../src/app.setup';
import {
  FaceCaptureOptions,
  FaceVerificationResult,
  FaceVerifier,
} from '../../src/modules/face/face-verifier';

class AlwaysMatches extends FaceVerifier {
  readonly provider = 'local' as const;
  async captureOptions(): Promise<FaceCaptureOptions> {
    return { provider: 'local', instructions: 'ML_KIT_LIVENESS_THEN_UPLOAD_CROP' };
  }
  async verify(): Promise<FaceVerificationResult> {
    return { provider: 'local', matched: true, score: 0.8, threshold: 0.45 };
  }
}

async function run(): Promise<void> {
  if (process.env.NODE_ENV !== 'test') throw new Error('The load server only runs with NODE_ENV=test.');
  const moduleRef = await Test.createTestingModule({ imports: [AppModule] })
    .overrideProvider(FaceVerifier)
    .useClass(AlwaysMatches)
    .compile();
  const app = moduleRef.createNestApplication();
  configureApp(app);
  const port = Number(process.env.LOAD_PORT ?? 3100);
  await app.listen(port);
  process.stdout.write(`Load server on port ${port}\n`);
}

run().catch((error: unknown) => {
  process.stderr.write(`Load server failed: ${error instanceof Error ? error.stack : String(error)}\n`);
  process.exit(1);
});
