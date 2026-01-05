import { Controller } from '@nestjs/common';
import { EventPattern, Payload } from '@nestjs/microservices';
import { PaymentService } from './payment.service';

@Controller()
export class PaymentController {
  constructor(private readonly paymentService: PaymentService) {}

  // Listen to order.created events from Kafka
  @EventPattern('order.created')
  async handleOrderCreated(@Payload() data: any) {
    console.log('📥 Payment Service: Received order.created event', data);
    await this.paymentService.processPayment(data);
  }
}
