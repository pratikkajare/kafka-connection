import { NestFactory } from '@nestjs/core';
import { MicroserviceOptions, Transport } from '@nestjs/microservices';
import { AppModule } from './app.module';

async function bootstrap() {
  const app = await NestFactory.createMicroservice<MicroserviceOptions>(
    AppModule,
    {
      transport: Transport.KAFKA,
      options: {
        client: {
          clientId: 'payment-service',
          brokers: ['localhost:9092'],
        },
        consumer: {
          groupId: 'payment-service-consumer',
        },
      },
    },
  );

  await app.listen();
  console.log('💳 Payment Service is running and listening to Kafka messages');
}
bootstrap();
