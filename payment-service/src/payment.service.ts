import { Injectable, Inject } from '@nestjs/common';
import { KafkaProducerService } from './kafka/kafka-producer.service';

@Injectable()
export class PaymentService {
  constructor(
    @Inject('KAFKA_PRODUCER') private kafkaProducer: KafkaProducerService,
  ) {}

  async processPayment(orderData: any) {
    console.log(`💳 Payment Service: Processing payment for order ${orderData.orderId}`);

    // Simulate payment processing
    await this.simulatePaymentProcessing();

    // Determine payment status (simulate success/failure)
    const paymentStatus = Math.random() > 0.2 ? 'SUCCESS' : 'FAILED'; // 80% success rate

    const paymentResult = {
      orderId: orderData.orderId,
      userId: orderData.userId,
      amount: orderData.amount,
      status: paymentStatus,
      processedAt: new Date().toISOString(),
    };

    // Publish payment.processed event back to Kafka
    await this.kafkaProducer.send('payment.processed', paymentResult);

    console.log(`📤 Payment Service: Published payment.processed event - Status: ${paymentStatus}`);

    return paymentResult;
  }

  private async simulatePaymentProcessing() {
    // Simulate payment processing delay
    return new Promise((resolve) => setTimeout(resolve, 2000));
  }
}
