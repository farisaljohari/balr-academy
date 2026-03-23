import { Column, Entity, ManyToOne, JoinColumn } from 'typeorm';
import { AbstractEntity } from '../../abstract/entities/abstract.entity';
import { DrillDto } from '../dtos/drill.dto';
import { DrillCategoryEntity } from '../../drill-category/entities/drill-category.entity';

@Entity({ name: 'drill' })
export class DrillEntity extends AbstractEntity<DrillDto> {
  @Column({ nullable: false, name: 'category_id' })
  public categoryId: string;

  @ManyToOne(() => DrillCategoryEntity)
  @JoinColumn({ name: 'category_id' })
  public category: DrillCategoryEntity;

  @Column({ nullable: false })
  public title: string;

  @Column({ type: 'text', nullable: false })
  public image: string; // base64 encoded image

  @Column({ type: 'text', nullable: false, name: 'video_url' })
  public videoUrl: string; // S3 video URL

  @Column({ nullable: true })
  public touches: string;

  @Column({ nullable: true })
  public reps: string;

  @Column({ nullable: true })
  public time: string;

  @Column({ nullable: true, name: 'time_unit' })
  public timeUnit: string; // 'min', 'sec', 'hour'

  @Column({ type: 'float', nullable: true, name: 'distance_feet' })
  public distanceFeet: number; // Distance in feet

  @Column({ type: 'float', nullable: true, name: 'distance_meters' })
  public distanceMeters: number; // Auto-calculated from feet (1 ft = 0.3 m)

  @Column({ nullable: true })
  public level: string; // Beginner, Advanced

  @Column({ nullable: true, name: 'age_group' })
  public ageGroup: string; // U-6, U-8, etc.

  @Column({ type: 'simple-array', nullable: true })
  public improves: string[]; // ['Touch', 'Coordination'] - UUIDs or names of improves

  @Column({ type: 'simple-json', nullable: true })
  public equipment: any[]; // [{ icon: 'ball', label: 'Ball' }, { icon: 'cone', label: 'Cone' }]

  @Column({ type: 'int', nullable: true, name: 'sort_order' })
  public sortOrder: number;

  @Column({ type: 'boolean', default: true, name: 'show_title' })
  public showTitle: boolean;

  @Column({ nullable: true, name: 'drill_type' })
  public drillType: string; // 'with_timer', 'without_timer', 'goal'

  @Column({ type: 'int', nullable: true, name: 'timer_per_rep' })
  public timerPerRep: number; // Timer per rep in seconds (for 'with_timer' type)

  @Column({ type: 'int', nullable: true, default: 10, name: 'break_time_between_reps' })
  public breakTimeBetweenReps: number; // Break time in seconds (default 10, for 'with_timer' and 'without_timer')

  @Column({ nullable: true, default: 'normal', name: 'drill_subtype' })
  public drillSubtype: string; // 'normal', 'left_right_feet', 'left_right_both_feet'

  @Column({ type: 'int', nullable: true, name: 'number_of_shoots' })
  public numberOfShoots: number; // Number of shoots/shots (for 'goal' drill type)

  @Column({ type: 'int', nullable: true, name: 'target_goals' })
  public targetGoals: number; // Number of goals required to complete (for 'goal' drill type)

  constructor(partial: Partial<DrillEntity>) {
    super();
    Object.assign(this, partial);
  }
}
