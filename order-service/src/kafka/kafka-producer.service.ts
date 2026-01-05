import { Injectable, Inject, OnModuleInit } from '@nestjs/common';
import { ClientKafka } from '@nestjs/microservices';

@Injectable()
export class KafkaProducerService implements OnModuleInit {
  constructor(@Inject('KAFKA_SERVICE') private kafkaClient: ClientKafka) {}

  async onModuleInit() {
    // Subscribe to payment.processed topic to receive payment status updates
    this.kafkaClient.subscribeToResponseOf('payment.processed');
    await this.kafkaClient.connect();
    console.log('📡 Order Service: Connected to Kafka');
  }

  async send(topic: string, message: any) {
    return this.kafkaClient.emit(topic, message);
  }
}
