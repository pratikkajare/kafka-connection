import { Injectable, Inject, OnModuleInit } from '@nestjs/common';
import { ClientKafka } from '@nestjs/microservices';

@Injectable()
export class KafkaProducerService implements OnModuleInit {
  constructor(@Inject('KAFKA_SERVICE') private kafkaClient: ClientKafka) {}

  async onModuleInit() {
    await this.kafkaClient.connect();
    console.log('📡 Payment Service: Connected to Kafka');
  }

  async send(topic: string, message: any) {
    return this.kafkaClient.emit(topic, message);
  }
}
